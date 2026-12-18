class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.22.tar.gz"
  sha256 "262c1596dba0ce626795891e59618f18a1305d7910247f75f53a5a2af4146142"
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
    manifest_sha256 "a8fb277502234533aaa0b01c4d6caa4f6894713bd6215ba7df6e6699b55b327f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "202dc6e61af1dd28683c309ac431ea265300ed6cd432c53f699001b828edd06b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "023bc121f4fd4d51adef75a478d0922a8ca396deb36353c44638bd0466456706"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b47b7fa8282c4b3e3961fb8bba5d29346e24eea4fa8e956130f9d7b583e633d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d61e28a6ead10cc5d0190858116c4ad9424838b67cdc23710da0c886be63e786"
    sha256 cellar: :any,                 x86_64_linux:      "280b22f893e02c57eff41f97b1c6b92c72fe400c442758914b1dde5176a0bf78"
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
