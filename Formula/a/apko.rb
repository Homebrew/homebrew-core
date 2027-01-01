class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "9f0e1f6355973842282b79bca4dbf8824e069ff974c9c4ce4439664a66e3fa07"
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
    manifest_sha256 "e0ee89e2d23d8fa058ec8e03c9a7590004d10cb10997764ffffe0b15dc524d0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5e13032ffec3ab3c256e183dcfae9bf2ee30305e27dc2dbbfb1e135df8b8350"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74860f7c8252d3ff1e7c5a2c6195c781639468fe395b67977e81e2e4745fd764"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "725693ca45189fc3222c19d9b0be498af6f6a6506378ff2b555e9604c1b11a6b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "663527e8d20565e8f6c273da7a71024b84283fed20ffd1a77fe2e1257ff5ea51"
    sha256 cellar: :any,                 x86_64_linux:      "7ad21d2ba670a1fe61304836619e0ccae61a269bcdcd3ad58d02d69981535a55"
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
