class Vedic < Formula
  desc "Simple Sanskrit programming language"
  homepage "https://vedic-lang.github.io/"
  url "https://github.com/vedic-lang/vedic/archive/refs/tags/v3.1.3.tar.gz"
  sha256 "6f188433ae7beda2435e224dc3b364ea4d0685ea544c100ec8de8d7e3bd61cd5"
  license "MIT"
  head "https://github.com/vedic-lang/vedic.git", branch: "main"

  bottle do
    manifest_sha256 "ac1cdf3b0127e5d8333aa3881305fb5a1142ebca2c9879dd056c67bea1fff924"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd7b4371f70c4ba914f681870c3dc9413dc42dfd41a7650853ef428444ebaf8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7bfcc953ad459ce358379f249886b2a340ff7ddedea5047975304a0f5461312"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f5300e3ed4372d39ee6f55ea59c44dd18b468a8d1f8612df610414282fe4218"
    sha256 cellar: :any,                 arm64_linux:       "053501b6fc05d7a3943d0f1d943cdaaae6a435788e5a5ff7a4f72e4e59d25f54"
    sha256 cellar: :any,                 x86_64_linux:      "71be00b0e00c8f0758ffcc5159c915eb3b7728db3ef429444ee0bf2c3fc66db9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
  end

  test do
    # hello world in vedic
    (testpath/"hello.ved").write <<~EOS
      वद("नमस्ते विश्व!");
    EOS
    assert_match "नमस्ते विश्व!", shell_output("#{bin}/vedic hello.ved")

    assert_match version.to_s, shell_output("#{bin}/vedic --version")
  end
end
