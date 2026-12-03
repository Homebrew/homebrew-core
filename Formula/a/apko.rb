class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.5.tar.gz"
  sha256 "798aa8e8caca6c59eaa7149deebe9076e766e77dd8ecedc96f8164f79b412d75"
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
    manifest_sha256 "6a82a58cca6ad6d3863d7e44ad71ed5f5a2cc57a58bfbcf062e8d56871f03d71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9a8c7602dcdaa06c93b71667ed56e9d9dc5dbc8452b49ddccbba4044e8fdbc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86a0b2deef97cfccc239aa42213162681fc56905236304a747bc0b2854372129"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dccb053c0a3a1b758a91f530549ad7b10f21fff04ae475116de7e05e9fb1797c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "67567340f1eee246c7bdcf75d2f20abebe5c08955b62e04f7d69ae085de35bf1"
    sha256 cellar: :any,                 x86_64_linux:      "50db7bbb3da5ee13f7d4e09dfe0b8cf84ee0907012c755922bed9dcb2783982c"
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
