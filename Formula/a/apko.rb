class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "7be2f14bbaef8af90c3cb12a9d6a05fcb9ad1529bd704e007df165e2560c7161"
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
    manifest_sha256 "721a46c92db93e51c94dfe330addfd5dc2155292a2cb3791a0318b6963cfebd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92e22b4da5458afb5b241f64cc523b02529be23f863e83776e43f7ab5be955ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e3a81412ce45e8dcb938310754590c3de877314aab0bc4d6ba7161160bcfc74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f3b9525390a5507dd23ac07ffe83e95cebe825381b8934cb335709eb4460d02"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb6d284c9a2baffb313d0c8ce6efdce41ad66914a347c7de2f1841693fd967d5"
    sha256 cellar: :any,                 x86_64_linux:      "99e0a6ea2d2ddd716a16134cd9680697327e37c002f1e449e7485de05b0e2626"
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
