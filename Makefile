.PHONY: web linux

web:
	flutter build web  --release --no-web-resources-cdn --tree-shake-icons --no-source-maps

linux:
	flutter build linux --release --tree-shake-icons
