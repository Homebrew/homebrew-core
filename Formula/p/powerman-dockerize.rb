class PowermanDockerize < Formula
  desc "Utility to simplify running applications in docker containers"
  homepage "https://github.com/powerman/dockerize"
  url "https://github.com/powerman/dockerize.git",
      tag:      "v0.26.0",
      revision: "22edd3551c3c14069cf53fc073a069f990406137"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b0d225ea016e7a6b8f3f7b24fa95023087d275615d76297086611d5184dd1338"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c3dea61a7c2f75caf6f35d87e7cbfe7f47295d4c54600f3ab9962ccf80a30a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c3dea61a7c2f75caf6f35d87e7cbfe7f47295d4c54600f3ab9962ccf80a30a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c3dea61a7c2f75caf6f35d87e7cbfe7f47295d4c54600f3ab9962ccf80a30a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b00f394d51fdd52a53ad4de1fbf83cfd00718399b5f02eb501e9174b9e18a7b"
    sha256 cellar: :any,                 x86_64_linux:      "4487cac039e10795fb0d0b4104783aef05045b120babfc8fe5693c2d036a2a91"
  end

  depends_on "go" => :build
  conflicts_with "dockerize", because: "powerman-dockerize and dockerize install conflicting executables"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"dockerize")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dockerize --version")
    system bin/"dockerize", "-wait", "https://www.google.com/", "-wait-retry-interval=1s", "-timeout", "5s"
  end
end
