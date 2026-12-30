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
    manifest_sha256 "6f418469a7ea48bc2c7ac3d38f02bed59882d36e268224d8c91d91517afb9154"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06b60d707690b885e728e2626a0975b7efa238645fc04e1ffe25a833788e22e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5fa89d95dbb1761785bd606a28b852b81c4a9d66927b10351478e58e8ecae19d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0973df56eb17289b5be5f9a993e83e081603c31fba0b501b030d0dec0628fb3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e88d52e3daed1f2329181aec86d3190af94aafe449a4f5daaedcf86b0a538a92"
    sha256 cellar: :any,                 x86_64_linux:      "4b166f2aeab22bffc2f3c706fd1933c2ee2093d00a464a10466acda87f33eb38"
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
