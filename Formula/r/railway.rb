class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.80.0.tar.gz"
  sha256 "efc5a6d6b173d3a87df053d16da4669781b547d5cdfae8fc5b82e26e07e22d4c"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "d3b47b0dd81855d61c8b9474594297f0d18b24a2cb010337dfa759b64d96906e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a023e03c8e6e276948bc42f88a9944bcd4a19001fab9b33e5a7af77b57307a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69757f1638dfdab150b1dbd6408e7c0670d5084bec2c2b94a188852f8aa9d1ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86bfd427b2cbe92fa845222eeef03aea7cbeda2c3a71db5a4adfe1c1b941a1fb"
    sha256 cellar: :any,                 arm64_linux:       "90413cda1d6f219f79e5b7680eda38a4e4385a894c1a9b86460e3829a05ce837"
    sha256 cellar: :any,                 x86_64_linux:      "74feb27aede29ebdf71de54de9112083584b55c18252f714164d7f2e05232a75"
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
