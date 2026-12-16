class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.89.3.tar.gz"
  sha256 "5a5ef1157b451c6ce4755e1a36aa1a9d44c13f156181b880b771ae6e209408ba"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "0bdfdf77b394887b55c30d1e62b1002d9d2540c9f2888370f7b57444ecd31c06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69efac475d66b9df158fe607765cf36c729cdc5a6e73e2283c91933a89f79495"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fad7387824dc9905a92182c94bbcc311fa3f767abe1c85888124ea00cd68cfdd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb4e567efc619014da8415ffbaff17e560a27ce8a0be1dad53ef80b15fd2eabd"
    sha256 cellar: :any,                 arm64_linux:       "12820cf84dc627a78c849c5d1826d1005577411aa2e41152c698defc923b5eae"
    sha256 cellar: :any,                 x86_64_linux:      "1653f8c12d57122473cf6d0ba709ba5187dad3971f2fe2c5763fe5a274222df2"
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
