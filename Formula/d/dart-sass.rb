class DartSass < Formula
  desc "Reference implementation of Sass, written in Dart"
  homepage "https://sass-lang.com/dart-sass"
  url "https://github.com/sass/dart-sass/archive/refs/tags/2.3.0.tar.gz"
  sha256 "cd7cc45b865709b8079dec380af1dd2479cc073a943ee0deb94e97067c4c53c7"
  license "MIT"
  compatibility_version 1

  # Some tags are used for sass-api/sass-parser
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "38f17309b13a5972c4db8d811f945246054f17628ef6ba78da48f85e135ca69d"
    sha256 cellar: :any,                 arm64_golden_gate: "70de26e2faed0fa837c46766716074544b4c785fea40cfe579fadf9e34886e44"
    sha256 cellar: :any,                 arm64_tahoe:       "3adc7f34c488d78395e7969064f61bf47ba80fcfbb724c364688857886b27751"
    sha256 cellar: :any,                 arm64_sequoia:     "373d40e2efc328d44f31b2081975057b70536b28a185aa9f33c981e1b5ccee17"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f6f377e9f5d572fde64fc04681e625f3abd54ff4f4ee715454fc828ecd86841"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "06588c5a2bfcd24a41f0fdcd381695efe28ecf419f9d5aa81542e789f8569495"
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
