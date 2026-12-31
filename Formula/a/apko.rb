class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.31.tar.gz"
  sha256 "4572ac96919af756435b61fb517c9fae02fbc532f0dbdfbd4d11a3c88e95ff3d"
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
    manifest_sha256 "3185f8d3fb5841fba523a3266be46ba5fccda7f118e96e61194f8e2d86705070"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13abc57423844fcc12faee333c38785a5cfc36e5d06cf2341fae02764d3566b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf0d5b3f5c11d1524e91b8b6dcb702b22f331ae2ed7898147359f971c6efec68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a70f7f7f96023acee4322b28387baf98047a24754bdf07396f010966076141af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53db7b9f1799121801c4700f09e5da787c2a94d86e448eb9f517348393e51245"
    sha256 cellar: :any,                 x86_64_linux:      "a5f526c00d3a4f148774a8d809f0eb888b6a79a0ae726b17ad2cf077d901f61f"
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
