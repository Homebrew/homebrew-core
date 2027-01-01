class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.32.tar.gz"
  sha256 "d61a17fd61d689a3396aed992065890ecacdd6f93db04326be0aba8fd11b3805"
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
    manifest_sha256 "0f680c402054ed523768d67b40973574740625f57099c41d0e0f9d7244ad23ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f69f470817c465be822f9f1799434ec5c5c95d5e7aa0816272bc0439b9a49f25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb9620324f2670a722cd12ff3d9e2fd5719d5400efca06138f403329c904d53b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7fc319fb2b123104d25bf914ab0fde674e462bd1ab026937f27d72006a49ab9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0edcd1a9de4191a2e9d04fc4a50162e8ae9958df9863793c9fb9910ea18191c9"
    sha256 cellar: :any,                 x86_64_linux:      "26300e9c5ecd444b8a513abde0ce6766d88a26c70a8f50fb33ed7178d89a5a56"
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
