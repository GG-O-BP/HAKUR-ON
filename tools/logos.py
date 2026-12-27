# SPDX-License-Identifier: MPL-2.0
"""Teacher-forced coordinate surprisal under LoGos-7B. No generated explanations."""
import json, sys, math, time
from pathlib import Path
from sgfmill import sgf, boards
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
MODEL = "YichuanMa/LoGos-7B"
REV = "7e3f1e7919467fc278646d8803fa1d9ebbb32e9d"
ALPHABET = "ABCDEFGHJKLMNOPQRST"

def positions(path):
    game = sgf.Sgf_game.from_bytes(Path(path).read_bytes())
    b = boards.Board(19)
    moves = []
    for n, node in enumerate(game.get_main_sequence()[1:], 1):
        color, (y,x) = node.get_move()
        grid = [[{None:0,'b':1,'w':-1}[b.get(18-j,i)] for i in range(19)] for j in range(19)]
        move = f'{ALPHABET[x]}{y+1}'
        seq = '\n'.join(moves)
        prompt = f'你是职业围棋棋手。在19x19棋盘中，X表示黑棋，O表示白棋。横坐标A-T跳过I，纵坐标自下而上1-19。预测最佳下一步位置。\n以下是当前的对局记录：\n{seq}\n当前盘面情况为:{grid}\n其中1表示黑棋，-1表示白棋，0表示空位。请直接回答下一步位置。'
        stem = '<answer>\n\\boxed{下一步颜色:'+('黑' if color=='b' else '白')+'}\n\\boxed{下一步位置:'
        yield prompt, stem, move
        b.play(y,x,color)
        moves.append(str(n)+('.X-' if color=='b' else '.O-')+move)

@torch.inference_mode()
def analyze(path, outfile, batch=6):
    tok = AutoTokenizer.from_pretrained(MODEL, revision=REV, padding_side='left')
    tok.pad_token = tok.eos_token
    model = AutoModelForCausalLM.from_pretrained(MODEL, revision=REV, torch_dtype=torch.bfloat16,
            device_map={'':'cuda'}, attn_implementation='sdpa', use_safetensors=True).eval()
    rows = []
    for prompt, stem, coord in positions(path):
        prefix = tok.apply_chat_template([{'role':'user','content':prompt}],tokenize=False,add_generation_prompt=True) + stem
        pre = tok(prefix,add_special_tokens=False).input_ids
        target = tok(coord+'}',add_special_tokens=False).input_ids
        assert tok.decode(target) == coord+'}'
        rows.append((pre, target, coord))
    results = []
    for i in range(0,len(rows),batch):
        chunk = rows[i:i+batch]
        width = max(len(p)+len(t) for p,t,c in chunk)
        ids = [([tok.pad_token_id]*(width-len(p)-len(t))+p+t) for p,t,c in chunk]
        masks = [[0]*(width-len(p)-len(t))+[1]*(len(p)+len(t)) for p,t,c in chunk]
        data = torch.tensor(ids,device='cuda')
        logits = model(data, attention_mask=torch.tensor(masks,device='cuda'),use_cache=False,
                       logits_to_keep=6).logits.float().log_softmax(-1)
        for j,(_,t,c) in enumerate(chunk):
            logp = logits[j,-len(t)-1:-1,:].gather(-1,data[j,-len(t):,None]).squeeze().cpu().tolist()
            results.append(dict(n=i+j+1,coord=c,nats=round(-sum(logp),5),tokens=len(t)))
        print(len(results), results[-1],flush=True)
    assert len(results)==len(rows)>0 and all(math.isfinite(r['nats']) for r in results)
    Path(outfile).write_text(json.dumps(dict(model=MODEL,revision=REV,method='coordinate + closing brace, conditional NLL in nats; no search',moves=results),indent=2))
if __name__=='__main__':
    for i in range(1,len(sys.argv),2):
        analyze(*sys.argv[i:i+2])
        torch.cuda.empty_cache()
