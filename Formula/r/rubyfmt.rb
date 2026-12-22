class Rubyfmt < Formula
  desc "Ruby autoformatter"
  homepage "https://forge.external.talenet.org/fable/rubyfmt"
  url "https://forge.external.talenet.org/fable/rubyfmt/archive/v1.0.0.tar.gz"
  sha256 "a8855aa0617aca6bf0ff4790defc9a37a2285cae39e1d5a5bcec6e06ec5ad51e"
  license "MIT"
  head "https://forge.external.talenet.org/fable/rubyfmt.git", branch: "trunk"

  # Upstream pushes version tags before the corresponding release is published
  # and also creates pre-releases with tags like `v1.2.3-4`, so we check the
  # release that the "latest" URL redirects to.
  livecheck do
    url "https://forge.external.talenet.org/fable/rubyfmt/releases/latest"
    regex(%r{/releases/tag/v?(\d+(?:\.\d+)+)$}i)
    strategy :header_match
  end

  bottle do
    manifest_sha256 "8d1df98e3c874a1dfa92cdf3ba9920f71944558ef9afbbf63fe2298c12639f99"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69e68e1ddfc46e2d156df6b468e453864932c7f896712d81bfd17e9a46f0f95a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "660b95e4249edb3c06a55d9010769a33970ff8519404ba59ddf711b4d78d99c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bde10b8a968ded7b0531e589ab219ac50ebb30035dcfc58f642e940da4442732"
    sha256 cellar: :any,                 arm64_linux:       "88e84d8f008c9b9e727281172def010db5aede49ed7b1e18f77ba3a3aa0988c5"
    sha256 cellar: :any,                 x86_64_linux:      "001a1a9b3dad3ebff1b9e0f00432f25d713f2d1f259554f6862f5266a5a6958f"
  end

  depends_on "rust" => :build
  uses_from_macos "llvm" => :build # for libclang to build ruby-prism-sys

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    bin.install bin/"rubyfmt-main" => "rubyfmt"
  end

  test do
    (testpath/"test.rb").write <<~RUBY
      def foo; 42; end
    RUBY
    expected = <<~RUBY
      def foo
        42
      end
    RUBY
    assert_equal expected, shell_output("#{bin}/rubyfmt -- #{testpath}/test.rb")
  end
end
