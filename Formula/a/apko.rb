class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.6.tar.gz"
  sha256 "5644086f409da0c2d4006406a3cb3819b5ac902565819e6b18ba9a5cd63a4c88"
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
    manifest_sha256 "c482daab08bf4eaeb68d3c9a4b27d8906367d379b80b0c037399bd9706149df0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d849d85b10ae9decd14d9d377655761f1d6468c5fdc8bc25ff052b985bd72aeb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8a2c1a4f51226ada5018df6808e043ef9c4ed934c66a886c1f969f1e431b1ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "062f4b8871555e4c93c76236b84bbe93716370e809a12667742ff85b89f834b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "689c06e2325c181c84781ab6e2a45cc52a65199b4fc9bda2268d0549079639e8"
    sha256 cellar: :any,                 x86_64_linux:      "f01d3c8d0e8c8f5d781643bbdb5639b43f399b1250ec56636383ca6ce2f494bf"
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
