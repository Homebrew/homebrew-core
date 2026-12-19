class DartSass < Formula
  desc "Reference implementation of Sass, written in Dart"
  homepage "https://sass-lang.com/dart-sass"
  url "https://github.com/sass/dart-sass/archive/refs/tags/2.2.0.tar.gz"
  sha256 "f2e7df29505f0420769accae34896b5def0b4b543dbdadd37abcf10c78cb0925"
  license "MIT"
  compatibility_version 1

  # Some tags are used for sass-api/sass-parser
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a92b4df686ca6c5543762998921716fc0c381e763aea6c43ea86e81f3dc57767"
    sha256 cellar: :any,                 arm64_golden_gate: "562d6f61bcb1a17ffa73bfbc5b16aef57dccd3d62abea6d942ca197e61abd8ad"
    sha256 cellar: :any,                 arm64_tahoe:       "f50c7c634695dbc4e6032d163b8e81b02eef642785983a79b055e880edb88658"
    sha256 cellar: :any,                 arm64_sequoia:     "2452a12f3960033112dd398b69e36c84929eabf95a0476e401025e129f56bedf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c0453fc7ba7e3a82288850b77bdc6d03b55dd9d0abf00e8bc1eb39583adec1f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f09548cc5151799ccb9e7fc525dc4fbc4bd002bb55537581188bb816c266fc9e"
  end

  depends_on "buf" => :build
  depends_on "dart-sdk" => :build
  depends_on "dartaotruntime"

  resource "language" do
    url "https://github.com/sass/sass/archive/refs/tags/embedded-protocol-3.4.0.tar.gz"
    sha256 "fc83f0ba13ecd5fee23566aa7372b8c5a369a8cc4840cb7fd4d8f2c752480c9b"

    livecheck do
      url :url
      regex(/embedded-protocol[._-]v?(\d+(?:\.\d+)+)/i)
    end
  end

  deny_network_access!

  def fetch
    ENV["PUB_ENVIRONMENT"] = "homebrew:sass"
    ENV["DART_SUPPRESS_ANALYTICS"] = "true"

    (buildpath/"build/language").install resource("language")

    system "dart", "pub", "get"
  end

  def install
    with_env(UPDATE_SASS_PROTOCOL: "false") do
      system "dart", "run", "grinder", "protobuf"
    end

    language_version = resource("language").version
    args = %W[
      -Dversion=#{version}
      -Ddart-version=#{Formula["dart-sdk"].version}
      -Dcompiler-version=#{version}
      -Dprotocol-version=#{language_version}
    ]
    system "dart", "compile", "aot-snapshot", "--output", "sass.aot", *args, "bin/sass.dart"
    libexec.install "sass.aot"

    (bin/"sass").write <<~BASH
      #!/bin/bash
      exec "#{formula_opt_bin("dartaotruntime")}/dartaotruntime" "#{libexec}/sass.aot" "$@"
    BASH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sass --version")

    (testpath/"test.scss").write(".class {property: 1 + 1}")
    assert_match "property: 2;", shell_output("#{bin}/sass test.scss 2>&1")

    (testpath/"input.scss").write <<~SCSS
      div {
        img {
          border: 0px;
        }
      }
    SCSS

    assert_equal "div img{border:0px}",
    shell_output("#{bin}/sass --style compressed input.scss").strip
  end
end
