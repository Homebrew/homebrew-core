class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.89.4.tar.gz"
  sha256 "131f78184728a1451bea54b5f12b7d6338102702e0dc5a083a388a28218fd3aa"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "565733777b1abb12b44f2c99dbadabab640bd04027ac750958d93e97af1fdc2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59f9779497b9ff7d9652428c05d40fe758c2da3f5b63e87da89e6453e7713cb6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28d2c74e4698ee80b2ded80505d26c2e37550d42eba8c070f5a68dc057bd12f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e03b88923c5f8ceea72fa80acc9079becd6f96e67955ba409007e25f59e642c"
    sha256 cellar: :any,                 arm64_linux:       "79e470e651715d5a4fd50167e4dc0cba50d00c6579ddbba126e07b098bdf19b8"
    sha256 cellar: :any,                 x86_64_linux:      "90681fa75db8ee02a21becaf7ef43f8fc5176275e9ce19120d2294a32b457bf1"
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
