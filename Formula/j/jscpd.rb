class Jscpd < Formula
  desc "Copy/paste detector for programming source code"
  homepage "https://jscpd.dev/"
  url "https://github.com/kucherenko/jscpd/archive/refs/tags/v5.4.4.tar.gz"
  sha256 "774201dbf5df9e266a0d19a334f9daa8f4750fe52fd92301872d1890c6996556"
  license "MIT"

  bottle do
    manifest_sha256 "6949699c32ffb4543ab041bac37ec97f9491680aa72ddd76eeb462817521eaed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fa02e5c13a446740c3b812a148a9ab950a11a5b1b89fc853bbc66cc5d97f2644"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "606c622e51c8b98554a900d7c0378aa477dd25f554d7d4f0fe66733174d729a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b137bc5485b091e1599e6693a6258ec96b0ccdf62e082d0848d045390ee4328"
    sha256 cellar: :any,                 arm64_linux:       "99fbce5cd1a78e81df834fc02bcddb3f0fc2186772cd457857d0178a76b15848"
    sha256 cellar: :any,                 x86_64_linux:      "0cfb3c6ac2c0a370ab8e712a0c98190d9fe724b42e5f6cda8314bbec75d0d291"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "rust/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rust/crates/cpd")
  end

  test do
    test_file = testpath/"test.js"
    test_file2 = testpath/"test2.js"
    test_file.write <<~JAVASCRIPT
      console.log("Hello, world!");
    JAVASCRIPT
    test_file2.write <<~JAVASCRIPT
      console.log("Hello, brewtest!");
    JAVASCRIPT

    output = shell_output("#{bin}/jscpd --min-lines 1 #{testpath}/*.js 2>&1")
    assert_match "Found 0 clones", output

    assert_match version.to_s, shell_output("#{bin}/jscpd --version")
  end
end
