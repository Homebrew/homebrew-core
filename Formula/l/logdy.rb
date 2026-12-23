class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.21.2.tar.gz"
  sha256 "e92b70b5a7bf1b6806cb065e086baea62a554806b55d6d6ef6902477814ff9be"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "8f1162878499eacd528a91f8467ef048870532385c66bab5a6dfccf99afc2319"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba9fcfaae3343b3a037fdeed8e57d2a111fbff7d96413d2c442aa7533ea2c961"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba9fcfaae3343b3a037fdeed8e57d2a111fbff7d96413d2c442aa7533ea2c961"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba9fcfaae3343b3a037fdeed8e57d2a111fbff7d96413d2c442aa7533ea2c961"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "380c3c7d818453f8ca82d6cb0b7245227fee008f62d6a47d877908aed0e9e6da"
    sha256 cellar: :any,                 x86_64_linux:      "5249c0cfc68b46da5d926cb506286b3d7418a262c51b372c08854f8c32715bd5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
