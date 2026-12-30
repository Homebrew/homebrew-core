class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.28.tar.gz"
  sha256 "5d15e4f8313b544c4de6eed41ada3d93b6a694a43b2b9de9adddf754c92661d6"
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
    manifest_sha256 "e1453b824cd5ed029de7bc88b1e9c4bbeabe714a7978d1ac22391a014450ebcd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0974c35142cdb7d56c9fce1a258335992985a848bf01cf09e0b853d8d08028eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f3baec60bba276ce90e8837da7aff64584adf6fab9eb6a1745a4c0531466dae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e7aa1161d537e1084d86458408146f61800c0f8855ca5ddf2bb9be3b517dee58"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9833414e169cdc2bd110c5b5a63a2e3a9863c59e41fa3b80aa96fa4f1c1056c5"
    sha256 cellar: :any,                 x86_64_linux:      "b5024d81951412c77c963594775d13569875621387ac5033ea246b383fdfa389"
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
