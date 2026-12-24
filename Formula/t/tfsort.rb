class Tfsort < Formula
  desc "CLI to sort Terraform variables and outputs"
  homepage "https://github.com/AlexNabokikh/tfsort"
  url "https://github.com/AlexNabokikh/tfsort/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "5fd632978f4e13c7841fbef7f46bd8122daee8897aca8080bc36f73331ddbba4"
  license "Apache-2.0"
  head "https://github.com/AlexNabokikh/tfsort.git", branch: "master"

  bottle do
    manifest_sha256 "b874a338c884cd1c5c198ba8de6fc6367833cb70330ba503924b18bbd620be7a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "091eaa42871a806e4426436e48687b611e35a774c9ae8c2ecfcfd0a7bfe30525"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "091eaa42871a806e4426436e48687b611e35a774c9ae8c2ecfcfd0a7bfe30525"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "091eaa42871a806e4426436e48687b611e35a774c9ae8c2ecfcfd0a7bfe30525"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "45f9a9d67bff87b658f876ca0f0b7889138ba06972b311d98783280c8f3b479b"
    sha256 cellar: :any,                 x86_64_linux:      "be951f841237edd01f13a0df3ae15f2a90219ab0cfdf9cadee8bd00e7744ce16"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"tfsort", shell_parameter_format: :cobra)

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
