class Moppy < Formula
  desc "Quits idle apps, servers and tools you forgot were running"
  homepage "https://serializer.github.io/moppy/"
  url "https://github.com/serializer/moppy/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "84c23d0dca76f5d2daea930260dffa170e3c102dc0457e640222eb4132f80fa6"
  license "MIT"
  head "https://github.com/serializer/moppy.git", branch: "main"

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  def install
    # A bottle has to run on every Mac. Otherwise build only for this one.
    archs = build.bottle? ? ["--arch", "arm64", "--arch", "x86_64"] : []
    system "./build.sh", buildpath/"out", "--disable-sandbox", *archs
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
      macOS may ask for its permissions again after an upgrade.
    EOS
  end

  test do
    request = '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
    assert_match "moppy_status", pipe_output("#{bin}/moppy --mcp", "#{request}\n")
  end
end
