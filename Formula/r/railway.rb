class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.84.0.tar.gz"
  sha256 "86eaba8df26a6037d7224b9311613c2faef0d21830749a9b4af51b8210f4fd19"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "897522035fb78c0f110ec8df1882747e5d24b6c45056174b0a9330ccdde2abb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1501fe69bd98b59bc5493006d30644f1c99b0ca9bef8db3cfe4a73c06cd62f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "224b1a378a0d87012f5a89cf158b0bea4284f3c5c4dc236712bfcce75437c8d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bae65043e2fc73972c6af3a442a16fc7016eb29e9e1d93e093c170fdcc2a40d6"
    sha256 cellar: :any,                 arm64_linux:       "5e929de3cdf489c0c644419204230d915540b274b2b951a31e87513d46fab169"
    sha256 cellar: :any,                 x86_64_linux:      "d7317951e9200556d8469094f46c92c79e2eb5fcc40ee110d834a277dbdbf2a6"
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
