class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.17.tar.gz"
  sha256 "0d759084f92f25d5e5c8baa65c257c7f572ef3a7333d16f427490a18172a1945"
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
    manifest_sha256 "189088d41939bab26bbbb4bc9eddcfebc9f19ab5f5fdc56bbb114418ba3aa0db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "deb987c7ddd56b9c339573acb4c23768540897bcc380c2996d460c8e9d38cc7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8f09cae35a5d40739ed84a439dee982e0aab7e4bd8b789ba9482295e9b2bd83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e40cc046b9614dc5e2daef91371ee8ba4f9a60fc907b8599ca30b7f90160825c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db5c9a6f0c19eb57d61d80d93fd5c706d0ad89b433540f323b237e62e29973e0"
    sha256 cellar: :any,                 x86_64_linux:      "b978784317fbd8505014243cc174410f620458d7e7a8570b2ff35de3ce41f09e"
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
