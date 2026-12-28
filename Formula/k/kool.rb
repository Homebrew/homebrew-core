class Kool < Formula
  desc "Web apps development with containers made easy"
  homepage "https://kool.dev"
  url "https://github.com/kool-dev/kool/archive/refs/tags/3.13.0.tar.gz"
  sha256 "8049ddbb9115f569b19eeee2e545d0534a523a19e61642cbc1d06c773f15d286"
  license "MIT"
  head "https://github.com/kool-dev/kool.git", branch: "main"

  bottle do
    manifest_sha256 "d2f44d90662c3942681b7c48401096c2167f83befba5925ce1d52ef9b3818221"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9828b8d12c576f9fab8c2219fdd5d7414fe0f6d8a90ae1ea0865dadc67962a8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9828b8d12c576f9fab8c2219fdd5d7414fe0f6d8a90ae1ea0865dadc67962a8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9828b8d12c576f9fab8c2219fdd5d7414fe0f6d8a90ae1ea0865dadc67962a8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d10d12e03883f5432ddebdb9132cf818ecec8247445db6b60592d5be98e8084f"
    sha256 cellar: :any,                 x86_64_linux:      "67759f38ad0e597b3907e6e86653d75298bf645f87e0790f1c48446be68b4a91"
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
