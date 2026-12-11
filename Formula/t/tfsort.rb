class Tfsort < Formula
  desc "CLI to sort Terraform variables and outputs"
  homepage "https://github.com/AlexNabokikh/tfsort"
  url "https://github.com/AlexNabokikh/tfsort/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "12c906578e0d8ab7f59ca923378df7393062a885152b5628fe4690520c0befb1"
  license "Apache-2.0"
  head "https://github.com/AlexNabokikh/tfsort.git", branch: "master"

  bottle do
    manifest_sha256 "d6ad3f8410bb79b23e0d2e6cae0b41ca1b0af124985b0e0ab34cb005aef9d819"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f04fbc42020b1a078a665538e6f036b240e019bf1855ca9c2180eee48964a835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f04fbc42020b1a078a665538e6f036b240e019bf1855ca9c2180eee48964a835"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f04fbc42020b1a078a665538e6f036b240e019bf1855ca9c2180eee48964a835"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "42d6954cf06984041121ff91cc26fcec9ded410c5666272da5c8f543582c96c9"
    sha256 cellar: :any,                 x86_64_linux:      "0e99a39397e044f21a0bfeaf2a9cef9afc1247a02b02ee8036023e76a817eccb"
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
