class Moppy < Formula
  desc "Quits idle apps, servers and tools you forgot were running"
  homepage "https://serializer.github.io/moppy/"
  url "https://github.com/serializer/moppy/archive/refs/tags/v0.1.6.tar.gz"
  sha256 "cb01785a7f7347a9c74ea69c58bbd446c30877cc58cb812b271c0c912f7679e6"
  license "MIT"
  head "https://github.com/serializer/moppy.git", branch: "main"

  bottle do
    root_url "https://github.com/serializer/moppy/releases/download/v0.1.6"
    sha256 cellar: :any_skip_relocation, arm64_sonoma: "cbdc2b3d55dfbc683621ef47ff56b26b7101fd587d004b3463aeae8d5db05e81"
    sha256 cellar: :any_skip_relocation, sonoma:       "cbdc2b3d55dfbc683621ef47ff56b26b7101fd587d004b3463aeae8d5db05e81"
  end

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  # Elsewhere Mole has no bottle and would have to be built, so Moppy installs it when it's first needed.
  on_sequoia :or_newer do
    on_arm do
      depends_on "mole"
    end
  end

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
