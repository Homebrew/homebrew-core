class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.85.2.tar.gz"
  sha256 "1f0059a0c95f8e2bfcdaae613eaedeebbce294c1c3f460d62feef5b28ca333c9"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "fab6a188b07197ec821f08494b67bf18b1a624413e2e218aab1881fc457cb8d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "16502fa819b3cfaafa5f82ec0cc3bcf83fe3c0a1b5a91423fe2fe085e69fce97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3cdf9b1c659969ef1879193458f9ebc68485c0b35f0bdc48aa13169b0a72bcf7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca8d1bb83b30295d28edc8bf8c993a98e5ab80b1a7ab7095b8fb5f0b45ec50ac"
    sha256 cellar: :any,                 arm64_linux:       "250555f873590faeeb07849f1ab6b26b771e70ef0fcbe521ac1255dc9ed76ba8"
    sha256 cellar: :any,                 x86_64_linux:      "63b6044a4b2ded8454aa3a1dc82d1ef5d7d0adf5c5cfd41e6b54c05fb6821b45"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
