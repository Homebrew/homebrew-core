class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.30.tar.gz"
  sha256 "c29cd90d2c9b91dcc6b5311db7c549ce1b04aa0c61667551506ba052b502a1c8"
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
    manifest_sha256 "e921657d722d5c75be8c37dbbd9cedb18138c676c7bc4f96184562dd93c36d06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f207a09f6411dbcf22867fcda41720ba4fc3642c013bd3b4356f3e6e5037c56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "397149d6551c37e49e3aa83e502443fdd58a4b7b55ed84a43e9ddcba250c60fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2b0246ab1d46fb192320bc2af65ce270ba094248422ae9d87f1ed0497f377bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3413afc9451eb0339d637cb84da77175ddca2c5ca2545e81575e7058455015b5"
    sha256 cellar: :any,                 x86_64_linux:      "a21c285090f709befdeb143756e6c9702657bf22b438354a7df3a1d708f012c2"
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
