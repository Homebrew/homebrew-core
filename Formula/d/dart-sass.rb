class DartSass < Formula
  desc "Reference implementation of Sass, written in Dart"
  homepage "https://sass-lang.com/dart-sass"
  url "https://github.com/sass/dart-sass/archive/refs/tags/1.109.0.tar.gz"
  sha256 "af600b2934d89a68dd820006ca33df70fe31a6a0492e38b03cc287b82d545d60"
  license "MIT"
  compatibility_version 1

  # Some tags are used for sass-api/sass-parser
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "130ce542435937dcbf155471d7ef58fec263ab711067b92981fc5d676e7edac0"
    sha256 cellar: :any,                 arm64_golden_gate: "71dc8c5a557afeebcb2454642babbbe8d29d03031f4e0df1b37f269a90e08235"
    sha256 cellar: :any,                 arm64_tahoe:       "3112f31eb61466a8eefd7727e5d110d157a3d0cdb4a849d5a9124eacdddda8c3"
    sha256 cellar: :any,                 arm64_sequoia:     "99f2891731c430032ee6840d7a09ca35031e1656b1244b8e860d2fcddab5bd3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52a3757652c282a17c96d7737b613b70dc9b435b1526a18b9d8394689ad157bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4ec6a1c0f609c6a1213a0101defecc2cb12bb364a26232980a5e2438cd00262a"
  end

  depends_on "buf" => :build
  depends_on "dart-sdk" => :build
  depends_on "dartaotruntime"

  # 1.107.0 needs `fatal_deprecation_except` from sass/sass main, which is not
  # in a tagged embedded protocol release yet (EMBEDDED_PROTOCOL_VERSION is still 3.3.0)
  resource "language" do
    url "https://github.com/sass/sass/archive/53e8d7548be7dc56b13e6914a82eedd69f0bd719.tar.gz"
    version "3.3.0"
    sha256 "f639f6ff603d89bd190bdf215b5caf4d11a29680db9f8c810782c888f36b5de8"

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
