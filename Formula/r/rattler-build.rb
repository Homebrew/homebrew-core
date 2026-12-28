class RattlerBuild < Formula
  desc "Universal conda package builder"
  homepage "https://rattler.build"
  url "https://github.com/prefix-dev/rattler-build/archive/refs/tags/v0.82.0.tar.gz"
  sha256 "9b06f15e8ec22bc892832531ae36db344938271e9f944872bd5c7ed10c5eddb4"
  license "BSD-3-Clause"
  head "https://github.com/prefix-dev/rattler-build.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7e00b50b6d2154666970c5d7b007e010cbdd96a06f406f2073d6a800058a669a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50e6add640a0c3e15a42ff25d0565985941f0f854f6a12e7c87316c447ceaeba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a483a6fc96946a6e0022eb53eb3ed146db2a43b5eded12e7aefdcdb4f2fef83d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f01b620668cfc0abf9b8c9efcb9078f331e8a13230fb366365ddcdedcdf8717"
    sha256 cellar: :any,                 arm64_linux:       "4377a4a134f339b7086df0f8fba1332d4d39eeec6d15cfe08dd4f28c00ca7d32"
    sha256 cellar: :any,                 x86_64_linux:      "802e3330cf0083af9a5b4d2b2e81326a38a15d096ec345ecb32d28ff7d7a33a8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"
  depends_on "xz"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"rattler-build", "completion", "--shell")
  end

  test do
    (testpath/"recipe/recipe.yaml").write <<~YAML
      package:
        name: test-package
        version: '0.1.0'

      build:
        noarch: generic
        string: buildstring
        script:
          - mkdir -p "$PREFIX/bin"
          - echo "echo Hello World!" >> "$PREFIX/bin/hello"
          - chmod +x "$PREFIX/bin/hello"

      requirements:
        run:
          - python

      tests:
        - script:
          - test -f "$PREFIX/bin/hello"
          - hello | grep "Hello World!"
    YAML
    system bin/"rattler-build", "build", "--recipe", "recipe/recipe.yaml"
    assert_path_exists testpath/"output/noarch/test-package-0.1.0-buildstring.conda"

    assert_match version.to_s, shell_output("#{bin}/rattler-build --version")
  end
end
