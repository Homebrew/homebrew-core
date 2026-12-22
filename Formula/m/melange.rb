class Melange < Formula
  desc "Build APKs from source code"
  homepage "https://github.com/chainguard-dev/melange"
  url "https://github.com/chainguard-dev/melange/archive/refs/tags/v0.67.0.tar.gz"
  sha256 "4b8adfa45530e217437f68c073a6eca9049a4a82d95a2e15c55a0444cca7e753"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/melange.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9a4a086f683534a1945e394fa0c6a4b2886c0916e41870d89b46a42e8e07cf44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b6709b29eba81383b55494daddf9e6989864215e73f5629203efcf2414985e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a39bcd907fab022f6423451719d9ab2fce5830e344f7fe98a562fc390636b6c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ce1b90067745946d04776a850bf9bda86e9b3628d76c2d71f01d685050e6308"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "86f033672b08b9e15092c231e73fe6eef76641e0f79735e67fb55b4be38b46a7"
    sha256 cellar: :any,                 x86_64_linux:      "cf469bcf455bba9f6f03aff42ae82094c6e30087bd31993a92863a23a0d2e8b8"
  end

  depends_on "go" => :build

  deny_network_access!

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

    generate_completions_from_executable(bin/"melange", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.yml").write <<~YAML
      package:
        name: hello
        version: 2.12
        epoch: 0
        description: "the GNU hello world program"
        copyright:
          - paths:
            - "*"
            attestation: |
              Copyright 1992, 1995, 1996, 1997, 1998, 1999, 2000, 2001, 2002, 2005,
              2006, 2007, 2008, 2010, 2011, 2013, 2014, 2022 Free Software Foundation,
              Inc.
            license: GPL-3.0-or-later
        dependencies:
          runtime:

      environment:
        contents:
          repositories:
            - https://dl-cdn.alpinelinux.org/alpine/edge/main
          packages:
            - alpine-baselayout-data
            - busybox
            - build-base
            - scanelf
            - ssl_client
            - ca-certificates-bundle

      pipeline:
        - uses: fetch
          with:
            uri: https://ftp.gnu.org/gnu/hello/hello-${{package.version}}.tar.gz
            expected-sha256: cf04af86dc085268c5f4470fbae49b18afbc221b78096aab842d934a76bad0ab
        - uses: autoconf/configure
        - uses: autoconf/make
        - uses: autoconf/make-install
        - uses: strip
    YAML

    assert_equal "hello-2.12-r0", shell_output("#{bin}/melange package-version #{testpath}/test.yml")

    system bin/"melange", "keygen"
    assert_path_exists testpath/"melange.rsa"

    assert_match version.to_s, shell_output("#{bin}/melange version 2>&1")
  end
end
