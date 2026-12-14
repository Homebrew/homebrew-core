class Tfsort < Formula
  desc "CLI to sort Terraform variables and outputs"
  homepage "https://github.com/AlexNabokikh/tfsort"
  url "https://github.com/AlexNabokikh/tfsort/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "a87dbd3fd3cbd483dccb338b8bc3e3d4f152e650e872c23ac41f05039b1509ab"
  license "Apache-2.0"
  head "https://github.com/AlexNabokikh/tfsort.git", branch: "master"

  bottle do
    manifest_sha256 "8996d7d62a3b2bad54c6185ee07de32c1fd7f9d6f57459d472d79ce4af3d23b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c004e6ef57abac694653a370c278a598596d7d982b8bdb6ee6097c36df1117f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c004e6ef57abac694653a370c278a598596d7d982b8bdb6ee6097c36df1117f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c004e6ef57abac694653a370c278a598596d7d982b8bdb6ee6097c36df1117f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c9c73d21967a6ebe303412b0303ee63ea8937d2fbef2f882509a2e020121892c"
    sha256 cellar: :any,                 x86_64_linux:      "1303e7db85cd681596d7f4b56d82ca0e5c64c3a1ab7308857eac7e8b93c4b9e7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)

    # install testdata
    pkgshare.install "internal/hclsort/testdata"
  end

  test do
    cp_r pkgshare/"testdata/.", testpath

    assert_empty shell_output("#{bin}/tfsort invalid.tf 2>&1")

    system bin/"tfsort", "valid.tofu"
    assert_equal (testpath/"expected.tofu").read, (testpath/"valid.tofu").read
  end
end
