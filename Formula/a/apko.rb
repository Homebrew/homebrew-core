class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "7be2f14bbaef8af90c3cb12a9d6a05fcb9ad1529bd704e007df165e2560c7161"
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
    manifest_sha256 "82b00064af3e62348704471a67e6db7bbc7c9aa7192e96bcdf064e0338e60c6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52f45ca498df8e6ae981e56f57daed8192bec00b67dac3fb56012719a323f76c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d7adbb145a6edf4a4e554a09544340510597c1a58322b76300a12a51ba79ead"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d4a84a9b6b5d65303cee28f46e2879612b79c75d8bd3e04a186e72f20afc7e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9f5b1fb4913f2de5f27b600e6ca2b805c79e17509940bc726ddeaa2c062039fb"
    sha256 cellar: :any,                 x86_64_linux:      "38ad8f319f02f4f4018fe082d30a1906dbb0a3465264a7cd26e2e3021874d870"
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
