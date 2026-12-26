class Moppy < Formula
  desc "Quits idle apps, servers and tools you forgot were running"
  homepage "https://serializer.github.io/moppy/"
  url "https://github.com/serializer/moppy/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "0f95a76626b73f0c3d375d6f01c59c4f82f9b0d8eecaa4c593a29d1fcf9a9093"
  license "MIT"
  head "https://github.com/serializer/moppy.git", branch: "main"

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  def install
    system "./build.sh", buildpath/"out", "--disable-sandbox"
    prefix.install "out/Moppy.app"
    (bin/"moppy").write <<~SH
      #!/bin/sh
      # Opens Moppy. With arguments, such as --mcp, it runs in the terminal.
      [ $# -eq 0 ] && exec /usr/bin/open "#{opt_prefix}/Moppy.app"
      exec "#{opt_prefix}/Moppy.app/Contents/MacOS/Moppy" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run "moppy" to open it. It appears in your menu bar.
      After an upgrade, quit Moppy and run "moppy" again.
      macOS may ask for its permissions again, because each version is built on your Mac.
    EOS
  end

  test do
    request = '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
    assert_match "moppy_status", pipe_output("#{bin}/moppy --mcp", "#{request}\n")
  end
end
