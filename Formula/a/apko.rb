class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.24.tar.gz"
  sha256 "236ae193a83c6537a586c38535ef781d41e3c2d2de21b5a544a5d0a397839b99"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/apko.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c217d4bfed210827f7617c5e905fd466ea8ffa5dd49784369ef7af73ec771c1b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "635d7a4fc67621243def4aeaffe9c2a1e042e09c426769b600897f00a77f9183"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ff5944174f511508c9647f018e5114df8c1ff7e491ffcc5728a63474db9ab5c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88d606a94fa7c9fb0764ba71f2b68230cfa8870ecf34b48ac8a66346d8d46514"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2456ed869690cec8d2b815ecff1a9e76a78d3ee30975d2cbfe81fdbb1e3ee8a9"
    sha256 cellar: :any,                 x86_64_linux:      "78e89036d21e2a1644b4ef83cde64c09926648f5cf29bdfb8902c73a65f7f4d8"
  end

  depends_on "go" => :build

  # `test do` block queries Alpine package repositories
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X sigs.k8s.io/release-utils/version.gitVersion=#{version}
      -X sigs.k8s.io/release-utils/version.gitCommit=#{tap.user}
      -X sigs.k8s.io/release-utils/version.gitTreeState=clean
      -X sigs.k8s.io/release-utils/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"apko", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.yml").write <<~YAML
      contents:
        repositories:
          - https://dl-cdn.alpinelinux.org/alpine/edge/main
        packages:
          - apk-tools

      entrypoint:
        command: /bin/sh -l

      # optional environment configuration
      environment:
        PATH: /usr/sbin:/sbin:/usr/bin:/bin

      # only key found for arch riscv64 [edge],
      archs:
        - riscv64
    YAML
    system bin/"apko", "build", testpath/"test.yml", "apko-alpine:test", "apko-alpine.tar"
    assert_path_exists testpath/"apko-alpine.tar"

    assert_match version.to_s, shell_output("#{bin}/apko version")
  end
end
