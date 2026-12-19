class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.91.2.tar.gz"
  sha256 "b0d17fc043dbd1b8d2f3b970fce37f1c389e374f0f7110cd0de94d0bdb21244f"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "4eb2d1f32e63c06ee449bf797403be5bf1662df4afa4efb2d27998658050f630"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "254274fa5d5f34c8e7a4ab19f81c32b5f932fe5152b386a06fd4f46fa9c10a2e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "653b813eeaeeb9d378ce7e66fd57da7beb1b618245c4fbec0ec3b925743ee6d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1264b101c7512ff592b23b00e132ad80c27195149ac1785a75f8185012e807bb"
    sha256 cellar: :any,                 arm64_linux:       "37febc57fefc644247ea41f13bf78e5ba533fb4c3fa6cb31ca0d7c3219e1dd20"
    sha256 cellar: :any,                 x86_64_linux:      "d0999e734b972442d64ce84116d5fc07744ebd8afce0840518f63585311e6eb1"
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
