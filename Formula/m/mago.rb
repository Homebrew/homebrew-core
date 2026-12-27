class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.72.1/source-code.tar.gz"
  sha256 "0ba112d46194981d38212e2b5397cc641877f881618d520c7846e9204e8f28b2"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "773b59583ccecc4dba7d3951df46f1a426c6cdee94a3d0443b266cb614be323c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9e622af7c9d9c7ffc2ca6aac4d4bea0cb6c40a849163e67752522009b8a0fdb2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72f52fc043595db8d555f247661ff7c25a274d399f6b79db6c4a77b2d8c20a35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7db8737684b2dca45823e5d246ff261f078d10fe2a5ec13a035cbeae65fc24c7"
    sha256 cellar: :any,                 arm64_linux:       "f6b2d09a6784ca16963d52bb5293d5abcd3ee3fab20df1a79af438dd12456b74"
    sha256 cellar: :any,                 x86_64_linux:      "150a764801e302b91a63a6e70f8bd1154f9092da5b93f3e3d04c2f48a992cf2b"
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
