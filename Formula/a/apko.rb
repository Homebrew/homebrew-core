class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.15.tar.gz"
  sha256 "0e5c5d6753a131165e9bd0438e76e9a3658ae7eb744e2831324d3cea0d8d92fa"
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
    manifest_sha256 "b31397ebefc39908898cfc0176a2efaea2e0fd654434d5c329396b39837990ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18ace4914ada1e20c105a4c73081be619bb32a16f8c0641a7db59ed7a3c4d24d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e3f59e822696c88db44c6a2ec0dab34f0b28b4bf91d1837bb57674eca3a6e8d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5cfdfbf82b2b09ef6176e7863318a99558d78edb92cf1249ce59fc60ba4f6e1e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2a54e78d90d34332c419a7d8b52513ea3456db178d0ac76449f47167bc94f123"
    sha256 cellar: :any,                 x86_64_linux:      "6512be6776952fc19690f9d5aeb08e1039eed371e8dff1f1905d261438990e5d"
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
