class Diffoci < Formula
  desc "Diff for Docker and OCI container images"
  homepage "https://github.com/reproducible-containers/diffoci"
  url "https://github.com/reproducible-containers/diffoci/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "9aec34f3cd60b4985b4b6205e62586514448c53915ece2427886eb0e5039639d"
  license "Apache-2.0"
  head "https://github.com/reproducible-containers/diffoci.git", branch: "master"

  bottle do
    manifest_sha256 "042c2759c00bf44325bb0dadc138a7d847913a77b7147ab3f5c1fe88da98305d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db68952c74ec104fd89124f41245140d79d8a867717edc4bf8f75417259317f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "db68952c74ec104fd89124f41245140d79d8a867717edc4bf8f75417259317f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db68952c74ec104fd89124f41245140d79d8a867717edc4bf8f75417259317f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b6e8bfd331c3d10c22c1b5b6b1841bfd3c6671a657262a9b57a82e61959673e3"
    sha256 cellar: :any,                 x86_64_linux:      "1a9610f22fe1f9470982c3aa27f40bac7da45271b14ebddd8062f86358be6ef4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/reproducible-containers/diffoci/cmd/diffoci/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/diffoci"

    generate_completions_from_executable(bin/"diffoci", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Backend: local", shell_output("#{bin}/diffoci info")

    assert_match version.to_s, shell_output("#{bin}/diffoci --version")
  end
end
