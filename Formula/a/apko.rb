class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.26.tar.gz"
  sha256 "47c597ce9b9085face48a99399abbd1e6c2c6090af8d73eaf6029f35653450ad"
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
    manifest_sha256 "9399a225fa202e5e80fa95dd7b677d319bdea71af9b58a72ddc58d40d39a0e78"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dade687d0e26d41f97b52509b053d947dcf6d6f10bf13ca8bd71608da1ad8ac6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "242dbe8eabb8d56ec1b3359b5a37a3805e112cd61fd7f648768381881052d380"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b99f6a64ec194701e3a8e3c63565732ac8090b261d2f7f6906ca4ddc47ef3f84"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "08d6f2fd249f90f9ff1315ca5ee5c84dd4d64dc3ceb473f8612e53519eb9726e"
    sha256 cellar: :any,                 x86_64_linux:      "baa6e0be2d9fc9c51afc4393434f3051be61d6d1ae58cc22575458b14005da98"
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
