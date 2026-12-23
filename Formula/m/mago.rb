class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.69.1/source-code.tar.gz"
  sha256 "49f4a36b273b286cb37b8723bad3746abc94f9820fcc4541a610b85ed60f9a5a"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "40abe64f04cf161a83a7e07eba1b8d1878367c99d2aca6a175c83a1e9e40c238"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7290722d6ceef4d17d59a6ff60930a2fbcec03116405d1b2e35a7117a8f0e285"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a9ca56bf5dc48c993f1ea58c7a89d869c9d429e334ee91e0323b690f44b2967"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc743272f0fa8af80321bff4801f8cbefef5da6312974ff0d34f3fbec67356e1"
    sha256 cellar: :any,                 arm64_linux:       "5aea095bb688b4ba076ec8d3bd713d3475f0023d62a0688ecb49589475328ec9"
    sha256 cellar: :any,                 x86_64_linux:      "ad07fb8d5058603279e2384988592ad01da020cd662d1ff1f979f161f791e160"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mago --version")

    (testpath/"example.php").write("<?php echo 'Hello, Mago!';")
    output = shell_output("#{bin}/mago lint . 2>&1")
    assert_match "Missing `declare(strict_types=1);` statement at the beginning of the file", output

    (testpath/"unformatted.php").write("<?php echo 'Unformatted';?>")
    system bin/"mago", "fmt"
    assert_match "<?php echo 'Unformatted';?>", (testpath/"unformatted.php").read
  end
end
