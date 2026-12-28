class PowermanDockerize < Formula
  desc "Utility to simplify running applications in docker containers"
  homepage "https://github.com/powerman/dockerize"
  url "https://github.com/powerman/dockerize.git",
      tag:      "v0.25.7",
      revision: "2b41bcfbd0433c937a3a65c19c74aab07f4cf8f7"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3019104d2b296638ff2976b49a31fef312d99bdb888d2fef7de6b626be702de0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6864dd75ba8e4bed84fa765466c8df55feef0302461a3286575e8200e08810c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6864dd75ba8e4bed84fa765466c8df55feef0302461a3286575e8200e08810c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6864dd75ba8e4bed84fa765466c8df55feef0302461a3286575e8200e08810c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f9ffb9c48436c690c4ae9472bb6ae872ca4164805e406b98dc0b9e0badb9f9e"
    sha256 cellar: :any,                 x86_64_linux:      "f62d64dd5f75df18aa82b5b0c36d9f9541e495840f3259a422e3efcdbe34825b"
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
