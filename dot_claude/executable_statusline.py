#!/usr/bin/env python3
import json, sys, subprocess, os
from datetime import datetime
from typing import Any

R = '\033[0m'
DIM = '\033[38;2;110;118;129m'
RED = '\033[31m'
CYAN = '\033[36m'
GREEN = '\033[32m'
YELLOW = '\033[33m'
MAGENTA = '\033[95m'
REVIEW_COLORS = {'approved': GREEN, 'changes_requested': RED, 'pending': YELLOW, 'draft': DIM}
RINGS = ['○', '◔', '◑', '◕', '●']
SEP = f' {DIM}|{R} '


def gradient(pct):
  if pct < 50:
    return f'\033[38;2;{int(pct * 5.1)};200;80m'
  return f'\033[38;2;255;{max(int(200 - (pct - 50) * 4), 0)};60m'


def ring(label, pct):
  return f'{label} {gradient(pct)}{RINGS[min(int(pct / 25), 4)]} {round(pct)}%{R}'


def git_info():
  try:
    out = subprocess.check_output(['git', '--no-optional-locks', 'status', '--porcelain=v2', '--branch', '--untracked-files=no'], text=True, stderr=subprocess.DEVNULL)
  except (subprocess.CalledProcessError, FileNotFoundError):
    return ''
  branch, staged, modified = '', 0, 0
  for line in out.splitlines():
    if line.startswith('# branch.head '):
      branch = line.removeprefix('# branch.head ')
    elif line[0] in '12u':
      staged += line[2] != '.'
      modified += line[3] != '.'
  status = ''
  if staged:
    status += f'{GREEN}+{staged}{R}'
  if modified:
    status += f'{YELLOW}~{modified}{R}'
  return f'{CYAN}#{branch}{R}' + (f' {status}' if status else '')


def fmt_duration(ms):
  s = ms // 1000
  d, s = divmod(s, 86400)
  h, s = divmod(s, 3600)
  m, s = divmod(s, 60)
  if d:
    return f'{d}d{h}h'
  if h:
    return f'{h}h{m}m'
  return f'{m}m{s}s'


data = json.load(sys.stdin)


def val(*keys) -> Any:
  d = data
  for k in keys:
    d = d.get(k, {}) if isinstance(d, dict) else {}
  return d or 0


def pr_info():
  number = val('pr', 'number')
  if not number:
    return ''
  state = val('pr', 'review_state')
  label = f'#{number} {state}' if state else f'#{number}'
  return f' \033]8;;{val("pr", "url") or ""}\033\\{REVIEW_COLORS.get(state, "")}{label}{R}\033]8;;\033\\'


def rate_limit(key, label, fmt):
  pct = val('rate_limits', key, 'used_percentage')
  if not pct:
    return None
  resets_at = val('rate_limits', key, 'resets_at')
  reset = f' {DIM}~{datetime.fromtimestamp(resets_at).strftime(fmt)}{R}' if resets_at else ''
  return ring(label, pct) + reset


model = ' '.join(filter(None, [
  val('model', 'display_name') or 'Claude',
  val('effort', 'level'),
  val('fast_mode') and 'fast',
]))
directory = os.path.basename(val('workspace', 'current_dir') or '')

print(SEP.join([
  f'{MAGENTA}{model}{R}',
  f'{CYAN}{directory}{R}{git_info()}{pr_info()}',
  f'{DIM}{fmt_duration(int(val("cost", "total_duration_ms")))}{R}',
]))

print(SEP.join(filter(None, [
  ring('ctx', val('context_window', 'used_percentage')),
  rate_limit('five_hour', '5h', '%H:%M'),
  rate_limit('seven_day', '7d', '%-m/%-d'),
  f'{DIM}${val("cost", "total_cost_usd"):.2f}{R}',
])))
