class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.21.tar.gz"
  sha256 "c42c739299aded092dba602be46b6029d990912da6a5545c2a322784782add47"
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
    manifest_sha256 "5357df00de4c7ac4f1aba697ab2530f43b96e7a03912d9701e097c6277b85e2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "25b02357081c7dad7cafccd557a4f916f836b4105fdf32be91f798e68fb150da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbd3880f4fc17976cc3b71700ebc6cb943a1736210136528fcaa79da5325f2fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b4d776773aac761cd8bb5170efc326cd01373971d1b7c2d56b33cd3de7fd6a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6b7fb03d07ba76c47ad0820f62999da231afff7e6f09fe09e06a566b4738ffd"
    sha256 cellar: :any,                 x86_64_linux:      "79f9d7e33676e6e4369d222c4b830987c9ca7c90c2caf38af1642640988f250e"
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
