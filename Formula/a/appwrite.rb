class Appwrite < Formula
  desc "Command-line tool for Appwrite"
  homepage "https://appwrite.io"
  url "https://github.com/appwrite/sdk-for-cli/archive/refs/tags/29.0.0.tar.gz"
  sha256 "5709acaea86e292886be18704564ef83573e151ffb2ed64cd7d5cc4d0b10cc38"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "190037c1fe8ea0e10952da80c8936ec11e1cac60029c8bb34c0bd52131218c13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfaed5abd55223731f658760422117bd8e68c5f11dc6ba88443885dcf343e987"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfaed5abd55223731f658760422117bd8e68c5f11dc6ba88443885dcf343e987"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfaed5abd55223731f658760422117bd8e68c5f11dc6ba88443885dcf343e987"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fef49de115b08e6656a08fac8fe52182ad9f33524e1f0826a1deb9f2010dc76e"
    sha256 cellar: :any,                 x86_64_linux:      "8ca3f4f88640066048c7087c6443e3820353ab25fcf54923127346829bd7210d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # `go mod tidy` needs module metadata beyond what `go mod download` fetches
    system "go", "mod", "tidy"
  end

  def install
    # https://github.com/appwrite/sdk-for-cli/blob/4399a3321898f40cf982acbd4859d506c9d4d9f4/.goreleaser.yaml#L19-L22
    system "go", "mod", "tidy"
    system "go", "build", *std_go_args(ldflags: "-X github.com/appwrite/sdk-for-cli/internal/app.Version=#{version}")

    generate_completions_from_executable(bin/"appwrite", "completion")
  end

  test do
    output = shell_output("#{bin}/appwrite client --endpoint http://localhost/v1 2>&1", 1)
    assert_match "Error: invalid endpoint", output

    assert_match version.to_s, shell_output("#{bin}/appwrite --version")
  end
end
