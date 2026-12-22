class Berglas < Formula
  desc "Tool for managing secrets on Google Cloud"
  homepage "https://github.com/GoogleCloudPlatform/berglas"
  url "https://github.com/GoogleCloudPlatform/berglas/archive/refs/tags/v2.0.22.tar.gz"
  sha256 "a79b5d511df6e8b6eea7f4704410e0f5e8cf39b0c305f98bbdcb78a6fb1f0c1e"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/berglas.git", branch: "main"

  bottle do
    manifest_sha256 "45f429c8c6e4700a4ecd2251b499e479e791323db0a5e222e5e1c05c6b3e561c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fdb4a900f670d607c8a82646e4155113b019ceae5ab2462cf652e14570f71c7b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fdb4a900f670d607c8a82646e4155113b019ceae5ab2462cf652e14570f71c7b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fdb4a900f670d607c8a82646e4155113b019ceae5ab2462cf652e14570f71c7b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ddec797b083131f4f111c6e427e313b788ab70cf5e67bd03dfba12aeab9280ba"
    sha256 cellar: :any,                 x86_64_linux:      "c0096727e781f9711bbc23172b3b3585f785f2a92bc5009f977c935db66daf5c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/GoogleCloudPlatform/berglas/v2/internal/version.name=berglas
      -X github.com/GoogleCloudPlatform/berglas/v2/internal/version.version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"berglas", "completion", shells: [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/berglas -v")

    out = shell_output("#{bin}/berglas list -l info homebrewtest 2>&1", 61)
    assert_match "could not find default credentials.", out
  end
end
