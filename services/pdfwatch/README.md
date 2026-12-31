# pdfwatch

## Description

Small User-Systemd-Service, that uses pdfid to check PDF-Downloads. Mostly written by Claude

## Files

```
pdfwatch (main script)
pdfid.py (copy of https://github.com/DidierStevens/DidierStevensSuite/blob/master/pdfid.py)
pdfwatch.service (simple systemd service to run the script and check every pdf download)
```

## Installation

```
mkdir ~/.local/bin ~/.local/share/pdfid
cp ./pdfwatch ~/.local/bin/
cp ./pdfwatch.service ~/.config/systemd/user/
cp ./pdfid.py ~/.local/share/pdfid/
chmod +x ~/.local/share/pdfid/pdfid.py ~/.local/bin/pdfwatch
ln -s ~/.local/share/pdfid/pdfid.py ~/.local/bin/pdfid
systemctl --user daemon-reload
systemctl --user restart pdfwatch
```
