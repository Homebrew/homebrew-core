class Jscpd < Formula
  desc "Copy/paste detector for programming source code"
  homepage "https://jscpd.dev/"
  url "https://github.com/kucherenko/jscpd/archive/refs/tags/v5.5.0.tar.gz"
  sha256 "b1622b6360360dc4d3af33f47f620f6c2d7026496a75b1d6440b461ea689beac"
  license "MIT"

  bottle do
    manifest_sha256 "dd17d22d6594c14a3f8d4aaf43de7ce6492c96032c7e4686d48fa702bafc392b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "172726a3136d96a5257d9bb759f47c729be4316769602934d359bb8d416ad372"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04f74139f7af45a1d574e6bc85b5842699ed054860647a8e25249efa1777c849"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1facaeba89252b89dd6712df6da7deac7b1f4f8979b98ff1832dc11df7a5c5b5"
    sha256 cellar: :any,                 arm64_linux:       "39111263d00b87b90269cf61c79a227ae02ccc04bdcfb9f750598b9345e493fd"
    sha256 cellar: :any,                 x86_64_linux:      "841ae2f672809292482bd317dbb0221125c3f9edf76b715bad937198fc3a027c"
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
