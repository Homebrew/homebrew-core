class Dockerize < Formula
  desc "Utility to simplify running applications in docker containers"
  homepage "https://github.com/jwilder/dockerize"
  url "https://github.com/jwilder/dockerize/archive/refs/tags/v0.17.1.tar.gz"
  sha256 "ac6f9a4d6e9d181a8931a6e0edbfc1cad592c85e094adc0e5228b269a9702c62"
  license "MIT"
  head "https://github.com/jwilder/dockerize.git", branch: "master"

  bottle do
    manifest_sha256 "5ae777fe51b2804fbf7f88d40c28b74c4067ebf0bbdfdbe6e21560c97c7686a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f39c2c8c837d65d46de90da270787c3c57c1eba35fabedfa2a56cec9369d054"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f39c2c8c837d65d46de90da270787c3c57c1eba35fabedfa2a56cec9369d054"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f39c2c8c837d65d46de90da270787c3c57c1eba35fabedfa2a56cec9369d054"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f0e3589ba321b7863903b401d2716c13d3d5141b37fb59da68e92bca1a8ebbe"
    sha256 cellar: :any,                 x86_64_linux:      "02e7f6e74e7a66c66bf527d5a596c1338356e10ba2d24a7246988725b870a681"
  end

  depends_on "go" => :build
  conflicts_with "powerman-dockerize", because: "powerman-dockerize and dockerize install conflicting executables"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.buildVersion=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dockerize --version")
    system bin/"dockerize", "-wait", "https://www.google.com/", "-wait-retry-interval=1s", "-timeout", "5s"
  end
end
