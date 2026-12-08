class Kool < Formula
  desc "Web apps development with containers made easy"
  homepage "https://kool.dev"
  url "https://github.com/kool-dev/kool/archive/refs/tags/3.10.0.tar.gz"
  sha256 "d4c17008a6738f330b5c1c6573f73a83e8eeb931aac3351d58ce7de0b13d1c3e"
  license "MIT"
  head "https://github.com/kool-dev/kool.git", branch: "main"

  bottle do
    manifest_sha256 "fe8763d7a197e3446307603a40fde267e9f8792c22ff3395d5b10e631df98d6b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d62e1a9905ea31f7d225809f47ec27d8c467a725324c21215b1bf2ff9252475"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d62e1a9905ea31f7d225809f47ec27d8c467a725324c21215b1bf2ff9252475"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d62e1a9905ea31f7d225809f47ec27d8c467a725324c21215b1bf2ff9252475"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "de1fce509214aae1e972b70155252050b9e89bfe24c61fc1ad7536938650d2c2"
    sha256 cellar: :any,                 x86_64_linux:      "e9cb5afed0d628b2c2f071e04c3f8c9d6d9512a137ac88475d7680418151f95e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X kool-dev/kool/commands.version=#{version}")

    generate_completions_from_executable(bin/"kool", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kool --version")
    assert_match "docker doesn't seem to be installed", shell_output("#{bin}/kool status 2>&1", 1)
  end
end
