class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.91.1.tar.gz"
  sha256 "443325e25f834f0242ef37a7712b817abcaf1a59131d46f13136cb1efab4b7ca"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "a061bfe2ddbfa61ea88f63c942d6c99a1601652303107e41780ec0a97d8d3f62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "997275b9e9ee1e69c8aba78652322c2e037607bda111a4a72794490d9c944976"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00e11d75444edbcd8889575f13350dabc89ce77e938b9ba9d2ba419287f51000"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6538a48ccf53ff2680ac63d8aa79fb69b7f4724530e02efb1a80449c2c5e9846"
    sha256 cellar: :any,                 arm64_linux:       "e1fbb034c236fb5b3a45c5eb2e27b001924102488d50be28f9a3b42d833b4568"
    sha256 cellar: :any,                 x86_64_linux:      "1ae8be0ffa0e48e364d42cc7673962a7091b6b7e907237a98de7d3a62531dea3"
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
