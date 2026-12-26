class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.70.1/source-code.tar.gz"
  sha256 "75e7bd72f07323e70993027599f738ab24079097a8b1561ef369b3b56dd3a721"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "666157b2985353cdb1adb2d1e3a775f34a3e6c873be66641b8a835a6c807133b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c87072f7e5724742a5bde7f181570e5d300a97e7e5f22f6bbfe234f43a58c5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae005a558e6e843413fea5deb0f4749f97eb36da1d693d84215e50cdfa6aec5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1253235973d4af7ed3318ee7d4950f9df2b513b737ba971d12f6c8a9f17c57df"
    sha256 cellar: :any,                 arm64_linux:       "cec9de698d2004c9cd4f3088bfefcc6f61c97608c0bfdfa0bff45dc1cfb66de7"
    sha256 cellar: :any,                 x86_64_linux:      "85bb3adc1084f37b887b8108d9248f20ed17f8f43e70def9b07af13d7f69dc90"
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
