class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.7.3.tar.gz"
  sha256 "6702e7ddd4b5c706184b4eadce84f6d331fbdaeb88971b18c9b7d248a0a97b3e"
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
    manifest_sha256 "29486c607e6f78e7f06aadc4bb3ba75cdb7bcba23b930add1b451b2309ed5855"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9f532d359d8800dc6359db47349ce1fe0eccb767ac11f7db5ba5443c14e39c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9f532d359d8800dc6359db47349ce1fe0eccb767ac11f7db5ba5443c14e39c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9f532d359d8800dc6359db47349ce1fe0eccb767ac11f7db5ba5443c14e39c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3166f6f37f7b0778ec6140336c3549d83b8a03b2cb1128e106721d5989649b0"
    sha256 cellar: :any,                 x86_64_linux:      "25b2ba53e1696295398d6ddf7fd5c383bf960c3b484a2e4500e8acb825c2fed6"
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
