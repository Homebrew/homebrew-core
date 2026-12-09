class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.13.tar.gz"
  sha256 "a10f6986bc427e6f5c6db87b7517e6a6f221c8f5b0865e7eaade88cea977aaf6"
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
    manifest_sha256 "53d18881e66b4860a26c5ccb6b83e721dfe71a6d7806e6971df39507379a3351"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2a04eac34909c5d70872d32825e830fd1c63b771759f1889556909d418e429d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f15e85c322f41b492a3d6233f96f053974849f1f732b2dbcb87d0f634400497"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52ed5ef744793141f0c76b2ebaf5552630a97bf20e0e42f05f5211f506041792"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a8cd2e7dc32207048fc94dce51a31f8413bc1f64566ba16e7cbb1303fb2c2d9"
    sha256 cellar: :any,                 x86_64_linux:      "3692e3e4985f884201c517ee2c09b711d8b83bd1fb1424520549917c01ff6a8a"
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
