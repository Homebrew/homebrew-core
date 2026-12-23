class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.21.2.tar.gz"
  sha256 "e92b70b5a7bf1b6806cb065e086baea62a554806b55d6d6ef6902477814ff9be"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "38f661457e2ba1eb790693d8d79d05011cbb2a41088aea553ebcd0b1a9ae4bdb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf8018f823c87b9528e6c0ac81b7e9f46764212efe0190bb6af00054a236724a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf8018f823c87b9528e6c0ac81b7e9f46764212efe0190bb6af00054a236724a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf8018f823c87b9528e6c0ac81b7e9f46764212efe0190bb6af00054a236724a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3c8df4052fe9e4cd7ddd89af8b140a25b236fcddc6f63f2b94dae935f2f8e5a9"
    sha256 cellar: :any,                 x86_64_linux:      "1cfaee17e3c7261a6cd87f6a6da21481c3cd17efb17cccaba4e8bcd5036c2f47"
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
