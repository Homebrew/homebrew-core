class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.25.tar.gz"
  sha256 "2f3f2eac3f3924f49da7bf2edcad8db38275c2909674006961adaa090e6a4cec"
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
    manifest_sha256 "e10b05f71ddb93a07577645fd7cff472709e7cbe0859ebd8094c75311636d0c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99f5c6885f0edc0a7af3610e841c3442861b8390dcbe046c188602ddc4f36f58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df29d3590a2429b0e28be002efdce65f0af6fc03ace28237999740538db8adce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a65b40b6531b04a9ec4aea840dd320c8ef8ae88fef875f37f3da96cb3af0ca61"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dbcb11896e465fefe7bca438ab01ccee513383954e8804cab25e9ad55729576b"
    sha256 cellar: :any,                 x86_64_linux:      "5bc4525bfa68be8aac94b7fd3da46863dbe51f5e388bdec21679c9af36eed911"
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
