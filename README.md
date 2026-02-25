# Typora + Gyazo uploader

Typora custom uploader script that uploads local images to Gyazo.

## 1. Prepare a Gyazo token

1. Open [Gyazo API docs](https://gyazo.com/api?lang=ja).
2. Create/get your access token from your Gyazo developer settings.

## 2. Put the token on your machine

Use one of the following:

- Environment variable: `GYAZO_ACCESS_TOKEN`
- Token file: `~/.config/gyazo/token`

Example:

```bash
mkdir -p ~/.config/gyazo
printf '%s\n' 'YOUR_GYAZO_ACCESS_TOKEN' > ~/.config/gyazo/token
chmod 600 ~/.config/gyazo/token
```

## 3. Configure Typora

Open Typora settings and follow [Upload Images](https://support.typora.io/Upload-Image/):

1. `Preferences` -> `Image`
2. Set `When Insert Local Images` as needed
3. Set `Upload Service` to `Custom Command`
4. Command:

```bash
/PATH/upload_to_gyazo.sh
```

Typora will pass image paths as arguments. The script prints one Gyazo image URL per line.

## 4. Make script executable

```bash
chmod +x /PATH/upload_to_gyazo.sh
```
