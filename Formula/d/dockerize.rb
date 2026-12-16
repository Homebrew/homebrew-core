class Dockerize < Formula
  desc "Utility to simplify running applications in docker containers"
  homepage "https://github.com/jwilder/dockerize"
  url "https://github.com/jwilder/dockerize/archive/refs/tags/v0.17.1.tar.gz"
  sha256 "ac6f9a4d6e9d181a8931a6e0edbfc1cad592c85e094adc0e5228b269a9702c62"
  license "MIT"
  head "https://github.com/jwilder/dockerize.git", branch: "master"

  bottle do
    manifest_sha256 "42b8856f3c4940f609995595a6aa0a5d5499baac351d973b4d225b6c1e0abecd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "19698212d2c12dd1e55dd7f7c2f1a98ae9789d33da3c5da172a95d25681c4b36"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19698212d2c12dd1e55dd7f7c2f1a98ae9789d33da3c5da172a95d25681c4b36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19698212d2c12dd1e55dd7f7c2f1a98ae9789d33da3c5da172a95d25681c4b36"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61ecc99bdc4649bf44740ff6827bb28816f8b8dab0531b75a5501b9fd602c03c"
    sha256 cellar: :any,                 x86_64_linux:      "48fe849ad5f39a86ae609a2ea3d63543f2da2a8d7ade641311b9f03532c19568"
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
