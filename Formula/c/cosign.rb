class Cosign < Formula
  desc "Container Signing"
  homepage "https://github.com/sigstore/cosign"
  url "https://github.com/sigstore/cosign.git",
      tag:      "v3.1.7",
      revision: "b885999ed48e497e2d8992e9bb89a3b69eedf687"
  license "Apache-2.0"
  head "https://github.com/sigstore/cosign.git", branch: "main"

  bottle do
    manifest_sha256 "77a2b6f6700673662c079c0c53a9193dbdf7f480f2cef727ef4f3d18fe178b4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82361777346d6480c71a4bcb66a742f4035737f724652684b69fc17f2b80da53"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82361777346d6480c71a4bcb66a742f4035737f724652684b69fc17f2b80da53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82361777346d6480c71a4bcb66a742f4035737f724652684b69fc17f2b80da53"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8d4528505f66ac8eacc185ec7e407fe9e27c7c5ea634a1998d880bb6b86bada9"
    sha256 cellar: :any,                 x86_64_linux:      "45b2d189d29217db1e1e7d1abb167d573852740f3a3d6814f9db016b5768815c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    pkg = "sigs.k8s.io/release-utils/version"
    ldflags = %W[
      -X #{pkg}.gitVersion=#{version}
      -X #{pkg}.gitCommit=#{Utils.git_head}
      -X #{pkg}.gitTreeState="clean"
      -X #{pkg}.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/cosign"

    generate_completions_from_executable(bin/"cosign", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Private key written to cosign.key",
      pipe_output("#{bin}/cosign generate-key-pair 2>&1", "foo\nfoo\n")
    assert_path_exists testpath/"cosign.pub"

    assert_match version.to_s, shell_output("#{bin}/cosign version 2>&1")
  end
end
