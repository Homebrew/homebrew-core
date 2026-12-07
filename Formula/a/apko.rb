class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.8.tar.gz"
  sha256 "921edf306b763f47e061f9d20ff5b3d4487caf0d5a97ef890bb3da2f1d71e4d0"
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
    manifest_sha256 "f0d9ee3ec89bc2fb6a9c10b899c366f8eda9cee66e2c9096aac4f294ca0ca9c8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a61cacdb3e63bbb2c8bb9d64ab9192545510c65d4a420e3f41ce8cf881dff782"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b000dc348fc4f24d452ba65c366e939fc6bd62e99bf355c5c11252d4f3f8876a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9abc0bb4e83a471282a84763e6e01c21e3991f1acfea9f7883ee8ce749b80a32"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1bd18ff7b4e7a63fb66d5c7234989949d7aae7335b63740170895e8af2ba1464"
    sha256 cellar: :any,                 x86_64_linux:      "dcf4c40d027ad627189aeb5c88ef889e8d491600ada08af9ea94a96550673cef"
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
