{
  flake.nixosModules.manga-to-tome = { pkgs, ... }: {
    systemd.services.manga-to-tome = {
      path = with pkgs; [
        findutils
        coreutils
        gnugrep
        unzip
        zip
        libavif
      ];
      serviceConfig = {
        Type = "oneshot";
        StateDirectory = "manga-to-tome";
        PrivateTmp = true;
      };
      startAt = "*:0/15";
      script = ''
        set -euo pipefail
        seen=/var/lib/manga-to-tome/seen
        touch "$seen"

        find /tank/manga/mangas -name '*.cbz' -mmin +5 -print0 |
        while IFS= read -r -d "" file; do
          grep -qxF -- "$file" "$seen" && continue

          series=$(basename "$(dirname "$file")")
          name=$(basename "$file")
          if [[ $name == *_Chapter* ]]; then
            name="Chapter''${name##*_Chapter}"
          fi

          tmp=$(mktemp -d)
          unzip -q "$file" -d "$tmp/pages"
          find "$tmp/pages" -name '*.avif' -print0 |
          while IFS= read -r -d "" img; do
            avifdec -q 90 "$img" "''${img%.avif}.jpg" >/dev/null
            rm "$img"
          done

          info="$tmp/pages/ComicInfo.xml"
          if [[ -f $info ]]; then
            sed -i '/<Manga>.*<\/Manga>/d' "$info"
            sed -i 's|</ComicInfo>|<Manga>YesAndRightToLeft</Manga></ComicInfo>|' "$info"
          fi

          (cd "$tmp/pages" && zip -q -0 -r "$tmp/out.cbz" .)

          target="/tank/books/bindery/chapters/$series"
          install -d -o 1000 -g 1000 "$target"
          install -o 1000 -g 1000 -m 0640 "$tmp/out.cbz" "$target/$name"
          echo "$file" >> "$seen"
          rm -rf "$tmp"
        done
      '';
    };
  };
}
