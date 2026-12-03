class Terragrunt < Formula
  desc "Thin wrapper for Terraform e.g. for locking state"
  homepage "https://terragrunt.gruntwork.io/"
  url "https://github.com/gruntwork-io/terragrunt/archive/refs/tags/v1.2.4.tar.gz"
  sha256 "95c3b378e3a11199c35a6914464c5727a1bd45591b44dd4ffa3dc3957c798109"
  license "MIT"
  head "https://github.com/gruntwork-io/terragrunt.git", branch: "main"
  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bd35a91272a04b4af0a964cee0a10758f3e272cd140e022d9d36e76e0cc8c635"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99f37080f947e1f44c1e602aaa3d28aa461982bfcd2bf3543c49bf99a03eedd7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99f37080f947e1f44c1e602aaa3d28aa461982bfcd2bf3543c49bf99a03eedd7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99f37080f947e1f44c1e602aaa3d28aa461982bfcd2bf3543c49bf99a03eedd7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fce766f0802b2be254b607497888f1f381dfc8eea9189599cc4c6ba09aafdb48"
    sha256 cellar: :any,                 x86_64_linux:      "d8c1013af125fdbada83676a700efca42c8016692fc0f3a059b9ad8af7caac96"
  end

  depends_on "go" => :build

  conflicts_with "tenv", because: "both install terragrunt binary"
  conflicts_with "tgenv", because: "tgenv symlinks terragrunt binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/gruntwork-io/terragrunt/internal/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/terragrunt --version")
  end
end
