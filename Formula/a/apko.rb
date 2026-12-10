class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.14.tar.gz"
  sha256 "09a32ebea292f334b4481420d0b8df9d908a00fbf5c3a5884ea6548d2530e6c1"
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
    manifest_sha256 "8e7d527743a5788709bdeb15ebd0906d76b987b1894a7284972b8bdc93f26865"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b370a41a14050eeb1518e53f951cc4668d3c65ec6b49ee4c5e715ead1df98f2d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "606dd3ba8829dab15907498c346c42eee54691f12e7c23c0b5c7c89a3b11b9db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f83dd11d017b0994030ce2eaf0c89a966fe4c2593d4a8c1ccd1352cbba034aee"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e6bf29faf3f4ddc69a3072d3d31b358e676ee09d1d0c0fdcf563dc2e9535ab1"
    sha256 cellar: :any,                 x86_64_linux:      "aa6c5ca2cb461703e5a6ebb970b24eabfbf067794e91596cd10cd565ec0937e3"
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
