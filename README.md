# Resumable Hugging Face model downloads

`huggingface_hub` version 1.18.0 removed cross-process resume. The tools wrap a
pinned 1.17-series client. The pin restores resume. The tools add supervision, and a client interactive interface so you don't have to hunt for file paths or type in long repo names.

## What the tools do

- Resume a download after a crash or a reboot.
- Restart a download in tmux when it fails. One download per repo.
- Prove a download finished. The CLI can exit while a partial file remains.
- Show progress. Per file, per repo. Rate and estimate.
- Stop a live download. Keep the partials.
- Cancel a live download. Delete its partials.
- Clear stale partials. Delete partials for repos with no live download.
- Repair partials after a 1.18 client ran.

## Requirements

- Linux or macOS.
- tmux.
- bash.
- python 3.
- An `hf` CLI from `huggingface_hub` version below 1.18.

## Install

The repo ships an installer.

    ./install.sh

The installer copies the tools into a bin directory. It writes a starter config
into a config directory.

Edit the config. Set `HF_TOOLS_CLIENT` and `HF_TOOLS_HUB`.

## Use

All tools go through one command.

    hf-tool --resume
    hf-tool --clear
    hf-tool --status
    hf-tool --stop
    hf-tool --cancel
    hf-tool --verify
    hf-tool --rescue

### Resume an incomplete download

    hf-tool --resume

The tool lists cached repos with pending partials. The list is numbered.

Pick a number. Confirm. The tool resumes the chosen repo.

### Clear stale partials

    hf-tool --clear

The tool lists stale partials. Stale means no live download. The list is
numbered.

Pick a number. Confirm. The tool deletes the chosen partials.

`hf-tool --clear --yes` deletes every stale partial. Pass repo ids to scope the
list.

### Show download progress

    hf-tool --status

The tool reads the hub cache. It changes nothing there.

Per partial: size, expected size, percent, the delta since the last run, and
an active or idle flag. Per repo: bytes done against the expected total, plus
rate and ETA.

The expected total follows the include and exclude patterns of the live
download. File sizes come from a 12-hour cache, and a stale entry is marked.
Offline, unknown sizes print as '?'.

A rate needs two runs. The first run reports that it is measuring. Pass a hub
dir to override the configured one.

### Stop a live download

    hf-tool --stop

The tool lists active downloads. The list is numbered.

Pick a number. Confirm. The tool stops the chosen download.

`hf-tool --stop --all` stops every live download.

### Cancel a live download

    hf-tool --cancel

The tool lists active downloads. The list is numbered.

Pick a number. Confirm. The tool cancels the chosen download.

`hf-tool --cancel --all` cancels every live download and sweeps pending partials.

### Verify a completed download

    hf-tool --verify <repo_id>

The tool takes the repo file list from the hub. It checks that each file is in
the cache at the expected size. A download can exit 0 and leave a partial
behind. Verify fails on that.

An unfetchable list skips the check and exits 0. `--quiet` prints only
failures. The watchdog calls it after every download.

### Repair partials

    hf-tool --rescue

The tool lists partial groups that need repair. The list is numbered.

Pick a number. Confirm. The tool runs the repair for the chosen group.

`hf-tool --rescue <hub> run` runs the repair for real.

## Configure

Values resolve as: CLI arg, then env var, then config file, then default.

| key | meaning |
|---|---|
| `HF_TOOLS_HUB` | hub cache dir |
| `HF_TOOLS_CLIENT` | pinned `hf` binary |
| `HF_TOOLS_PYTHON` | python for status and verify |
| `HF_TOOLS_WORKERS` | parallel files for downloads |
| `HF_TOOLS_LOG_DIR` | session logs |
| `HF_TOOLS_SESSION_PREFIX` | tmux session prefix |

## License

MIT.
