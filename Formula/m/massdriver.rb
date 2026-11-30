class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.7.0.tar.gz"
  sha256 "9744222382e3380d83e60e621eed9db3dd40427f184b61b5e635a30a80f97907"
  license "Apache-2.0"
  head "https://github.com/massdriver-cloud/mass.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7e77dce2be6da351b85224ea30d4e4a46e33f89b80762d39aa7aa2b687a24c11"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fde8ed42dd9ee09cbc8a52bf1ab6f678d67aaaa0a0eaf14db38854f0a95983aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fde8ed42dd9ee09cbc8a52bf1ab6f678d67aaaa0a0eaf14db38854f0a95983aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fde8ed42dd9ee09cbc8a52bf1ab6f678d67aaaa0a0eaf14db38854f0a95983aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b81b36840da9ef88fec92eac39786b75a112d7a6f3d308d0b0be6aee501d07a3"
    sha256 cellar: :any,                 x86_64_linux:      "2d3369ed7c9ca42ea27d3bcbdcb3cb2ba0d67d887da43449ee6436de605f0b80"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/massdriver-cloud/mass/internal/version.version=#{version}
      -X github.com/massdriver-cloud/mass/internal/version.gitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"mass")

    generate_completions_from_executable(bin/"mass", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mass version")

    ENV["MASSDRIVER_ORGANIZATION_ID"] = "homebrew"
    ENV["MASSDRIVER_API_KEY"] = "test"
    output = shell_output("#{bin}/mass bundle build 2>&1", 1)
    assert_match "Error: open massdriver.yaml: no such file or directory", output
  end
end
