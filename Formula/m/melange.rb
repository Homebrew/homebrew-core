class Melange < Formula
  desc "Build APKs from source code"
  homepage "https://github.com/chainguard-dev/melange"
  url "https://github.com/chainguard-dev/melange/archive/refs/tags/v0.66.2.tar.gz"
  sha256 "33d5720665bda13a5afd753e4a18ba78d1021924d15c6138a8c9a89326215170"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/melange.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6f2f91e54186f1daa19e68d8fe7d83499e31f04f037198d3ed1086b43c371da0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f899671aa7a0a9b648b81eba3481ed23fd5c1d5cf0e46a6159a151ee74d1ed44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e750571968cc4c0920b84f1a20e09993497418092adca0c7802f879e18a9654e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ce3b300aef78710158b022b1169075cdfc2c7045ca0cc187da2b1a807ebc051"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "690370342f32a27d931fc20d1deb9ecd8a567a3ca48644d9f22f530d2d028aac"
    sha256 cellar: :any,                 x86_64_linux:      "4c9a365e58cd46b7fdf5bca34816b7b3e14825099ea2c858adda410bd3f425cb"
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
