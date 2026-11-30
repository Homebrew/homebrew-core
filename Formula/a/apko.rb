class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.4.tar.gz"
  sha256 "905478325d7361bbb14577652b9d45c378107959ffc458b51d15dda1b11ff050"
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
    manifest_sha256 "fd35e1c1b6b07d26a47b7cf06e6083fa891f9ffdcba219e2b448d616afa7f8bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5bbb278e1e54b4a522474456383604a6334f4e16eed8902c149d1f2a3fdc7b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9db8a3dbf1b475f0546f7f086c3eb8e0ed43f6868d856f52be5327f2cab267b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81f8b3d8dbe72095daa8520248632610df6a3bc8f2e494235237cd428e8c8332"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "828c638380d33a006c30b607947f9ed22e88b8a86ab5b481ca9e9029600d364b"
    sha256 cellar: :any,                 x86_64_linux:      "a1091c76029bd0fc42187704c42af8edbc09122b9ec962d6540e2798edb27ec1"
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
