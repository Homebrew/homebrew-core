class Kool < Formula
  desc "Web apps development with containers made easy"
  homepage "https://kool.dev"
  url "https://github.com/kool-dev/kool/archive/refs/tags/3.10.0.tar.gz"
  sha256 "d4c17008a6738f330b5c1c6573f73a83e8eeb931aac3351d58ce7de0b13d1c3e"
  license "MIT"
  head "https://github.com/kool-dev/kool.git", branch: "main"

  bottle do
    manifest_sha256 "72cf9439b3da62c9398611949d75cec24612893ea98111b66e72fe11f11ca610"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60386fec6d499e20e4b84cc0d5f2a6fecf3ea98dbf110c841ebc79717340fbb0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60386fec6d499e20e4b84cc0d5f2a6fecf3ea98dbf110c841ebc79717340fbb0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "60386fec6d499e20e4b84cc0d5f2a6fecf3ea98dbf110c841ebc79717340fbb0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e031b7a988304de235639eaeafbb1721fd519bf7eeb1ca0261ca06a15f428322"
    sha256 cellar: :any,                 x86_64_linux:      "269c191703459c83e4a719ccb6a2b755e677128e26e2313404cd5117baea7dd8"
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
