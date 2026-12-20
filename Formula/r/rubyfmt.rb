class Rubyfmt < Formula
  desc "Ruby autoformatter"
  homepage "https://forge.external.talenet.org/fable/rubyfmt"
  url "https://forge.external.talenet.org/fable/rubyfmt/archive/v0.15.0.tar.gz"
  sha256 "461bd404269e319966d92f0d4e11d93430e0ca2175f61551263e958bac50659d"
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
    manifest_sha256 "f54e4b04ef1d497982abe9105a5fdc1f84901acba79c7afb565dfc0486f120aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed73ee0876faa0f21e7e5a04107f3337d43817b8e331778def870ab38cd5bc5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2805da573d5f50dd7ee538a88e757c59b7546245b2b040548c644fb406e0e366"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7b1f1f214f703c90bfd132bb90135a68546ab13b727c31e3981b35d454c68f1"
    sha256 cellar: :any,                 arm64_linux:       "cfac2aeeba5417a5038e0069e0e791be8653b28c4a63e1e1795249da60171847"
    sha256 cellar: :any,                 x86_64_linux:      "863e40a8ec2635f021f6d1980fd7ceb643bdfe0cf7279459aaea49da7428a42f"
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
