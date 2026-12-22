class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.68.0/source-code.tar.gz"
  sha256 "d3a0d2a3d1ac953341798657259315f15b929446cc39b89383ba10b23819f05e"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "a35acd8d5dd38c9d66622e7d9af5056a22f51253f6e6aa9332b8588f8b97ac33"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83525c9c27d38badb242a660861b7bd416afa2958881a59c1cbbd237ed461681"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52453f7f90e1df82cde6544f0b4dd5045f504aeef22dd151ef4fb4a470aaf1c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb6c3c4f899c5ab21ef731e4864b1a568680f09f6738913c1796a926d8f1128a"
    sha256 cellar: :any,                 arm64_linux:       "0210b18c27a57dfe198b54bd61ed757914ffae96c900f79dae3ac8346992bb73"
    sha256 cellar: :any,                 x86_64_linux:      "e6d047c8e0564596984e6675c56f6abebd55d2f85a0284878e8b6f7661ae649d"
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
