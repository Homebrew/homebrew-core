class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.69.0/source-code.tar.gz"
  sha256 "748ebdb9b633da64b6b903c36b27eb656217ae5b4db6a87ca4add1bdda777b5f"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "b8762c6e150d8f65f065ec7a20ba3e56f8af127aa7471feeff78e46e2cc227b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "747bee7b63efaac48bc26aba151a55cabe4e011bd2c94cb5371dff5dfdab2dbf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f486ceea2d7ffab8d5c83f09fc7b908d53c69eadb52b08a0ebcd3165597ef523"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a01fd8f04912bcb7a446add23d40b1668d4701bf320ce8b88065b0967d5c1ce1"
    sha256 cellar: :any,                 arm64_linux:       "3a5393d47695e3751ba7542385182b2d46e2c7ef2910017607910dde22c62e41"
    sha256 cellar: :any,                 x86_64_linux:      "7b64796e574359fbdb2eebc02001e42dfc8d0b7541298db885cb284af03625b4"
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
