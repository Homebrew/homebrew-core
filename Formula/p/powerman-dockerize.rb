class PowermanDockerize < Formula
  desc "Utility to simplify running applications in docker containers"
  homepage "https://github.com/powerman/dockerize"
  url "https://github.com/powerman/dockerize.git",
      tag:      "v0.25.6",
      revision: "d1d669b1eb1d46d3af97b53b329fe3463aa9b9d2"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9da6dda492b3bca14d99abaa88daf352eca7373ae3679adbd5fba17e51476410"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4172ee6d6c0a9b2939eb38cd67a964a805fdc1e3a1ae6663e2ba3ba480518eca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4172ee6d6c0a9b2939eb38cd67a964a805fdc1e3a1ae6663e2ba3ba480518eca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4172ee6d6c0a9b2939eb38cd67a964a805fdc1e3a1ae6663e2ba3ba480518eca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38e51a96e35879ee4e6fb39a51ab2f61d82231fc04c624b0a006920c756c8db3"
    sha256 cellar: :any,                 x86_64_linux:      "af25724dad1a6dcce7cc058dd4c384d786aa14bcd6733bb8e39155b82f3257c6"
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
