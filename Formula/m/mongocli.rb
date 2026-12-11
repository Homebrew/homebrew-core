class Mongocli < Formula
  desc "MongoDB CLI enables you to manage your MongoDB in the Cloud"
  homepage "https://www.mongodb.com/docs/mongocli/current/"
  url "https://github.com/mongodb/mongodb-cli/archive/refs/tags/v2.0.12.tar.gz"
  sha256 "fe118d98a2eae5336fb2c633498fd1aa060e62dfb3e7490483d3d410a0580811"
  license "Apache-2.0"
  head "https://github.com/mongodb/mongodb-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7a067af3036ad4af67af5a95bd252fd9700dfd0a53ff94a1463361c2e0b64128"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f7350dcbea89757de2bde0dee0cd80864cd05fca5e36951a894e1983fed613d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3bb9bc53e60cd89f02d754de3f7bba6343c43e09799e0890cb6f25c07c22dbed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "175086be2530f45b64530522f0acdf5c5c6f0d6c7c3f85ba948a2385672998ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e301e9cdcf10e7c4556276503cdf5444c07774248ff9600244bf5fd42d2ae223"
    sha256 cellar: :any,                 x86_64_linux:      "3a8ac423f26cd420fbd80844febf12a2efca7dc79706022c55108e27b3feb14f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    with_env(
      MCLI_VERSION: version.to_s,
      MCLI_GIT_SHA: "homebrew-release",
    ) do
      system "make", "build"
    end
    bin.install "bin/mongocli"

    generate_completions_from_executable(bin/"mongocli", shell_parameter_format: :cobra)
  end

  test do
    assert_match "mongocli version: #{version}", shell_output("#{bin}/mongocli --version")
    assert_match "Error: this action requires authentication", shell_output("#{bin}/mongocli iam projects ls 2>&1", 1)
    assert_match "PROFILE NAME", shell_output("#{bin}/mongocli config ls")
  end
end
