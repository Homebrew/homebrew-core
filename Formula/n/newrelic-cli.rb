class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.5.tar.gz"
  sha256 "1458f0ef35ac01bfcea33187dcbe5d06b9afe557aeefaa71098454adcd9d776f"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2e1e69360dad04ea54ec3c4daeb67c79b555bcfff0d3591ac681c060e7928c08"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "46779df2e7e03d68d8b3c5a2177ef86db9c21fa06e5acedde090680df3c4f0e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0dcbe3515e27d985bfd4b56fe725010973172e98cb17fbd04cb0871e5bbefc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6331d44b55fa7ee6837da43d841efcc255b2b726278c6a0fff110e8e5aad210b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27c1b770865c5f3e92aee25847b643ebd8a034a3ce065da8f9da61534c165ff1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d9ce3a89724839c83bd52d14b63308462d5e947830dc00905a69c7c831e27174"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["PROJECT_VER"] = version
    system "make", "compile-only"
    bin.install "bin/#{OS.kernel_name.downcase}/newrelic"

    generate_completions_from_executable(bin/"newrelic", "completion", "--shell")
  end

  test do
    output = shell_output("#{bin}/newrelic config list")

    assert_match "loglevel", output
    assert_match "plugindir", output
    assert_match version.to_s, shell_output("#{bin}/newrelic version 2>&1")
  end
end
