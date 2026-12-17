class DartSass < Formula
  desc "Reference implementation of Sass, written in Dart"
  homepage "https://sass-lang.com/dart-sass"
  url "https://github.com/sass/dart-sass/archive/refs/tags/2.1.0.tar.gz"
  sha256 "89e9de64e720d58c191f5e2a67b2bd34867e2575618ed4a74ec57cac99c0a724"
  license "MIT"
  compatibility_version 1

  # Some tags are used for sass-api/sass-parser
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9ac4a2edd061d51e4bb4c3d1d46320b07975e5bf2e3765925be92e9004afac3c"
    sha256 cellar: :any,                 arm64_golden_gate: "574fb942d3ef53e022e9b4243a6e8af3f64692c528b9e7510b7d871340f92975"
    sha256 cellar: :any,                 arm64_tahoe:       "2db4e1726bbd20c4e8036a21c1a41c40bbbfadf0a5079e105d1bf894fd45f586"
    sha256 cellar: :any,                 arm64_sequoia:     "39ddb9f52da4ded3b17da3414c6cfa128550db55d3bbd3d8c9025279d625b5d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f164b13fcd3aca7635fd72466fb35a985dfe3115f59eea323146b5eb2cb95276"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36ffad6af5dfd92067c79c8d04f7407cf4c067f4a956c022e6006e2cd2688ff7"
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
