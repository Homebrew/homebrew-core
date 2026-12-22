class Kekkai < Formula
  desc "File integrity monitoring tool"
  homepage "https://github.com/catatsuy/kekkai"
  url "https://github.com/catatsuy/kekkai/archive/refs/tags/v0.2.15.tar.gz"
  sha256 "4abca54c09b897a9d5e12bbc4f3d70cff75e9f95ef0b6346730a57b0f569d204"
  license "MIT"
  head "https://github.com/catatsuy/kekkai.git", branch: "main"

  bottle do
    manifest_sha256 "0e2b5ee902435e15140abff395c4feab1123e21151a372a520b58738d672414d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9400028783362b616319d505b7fb5f25365358baf22e02f8c42a0e69bdca51b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9400028783362b616319d505b7fb5f25365358baf22e02f8c42a0e69bdca51b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9400028783362b616319d505b7fb5f25365358baf22e02f8c42a0e69bdca51b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "546b39072452ab5aadae7324866ec7027bc17f3e0a31a3617cdb8d353ae94f1a"
    sha256 cellar: :any,                 x86_64_linux:      "396bd71c23dc15d1210d11dfb41145f4d7f883973760bd002f6f2bf8bfc6159f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/catatsuy/kekkai/internal/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/kekkai"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kekkai version")

    system bin/"kekkai", "generate", "--output", "kekkai-manifest.json"
    assert_match "files", (testpath/"kekkai-manifest.json").read
  end
end
