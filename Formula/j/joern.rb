class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.707.tar.gz"
  sha256 "734db0d4405fcfdd58a0a333d3c43b9cf1eccff7e2323ea9fbcc88581f9ab722"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "6b2f8d4d3091b813b10f51e40057aad3d8cb5e56a482630ad5b2117cab3aabd4"
    sha256                               arm64_golden_gate: "1e734af8062e0bf2173fe9e5a24446f016691f42bb797d2fa9eef3878c96f727"
    sha256                               arm64_tahoe:       "dc8f9452f6179e513dfe373a92384d0023d655e38a0111d3098c10973f7caa25"
    sha256                               arm64_sequoia:     "74ed92649eeb823c7cc53c7dfb3fdef1041b8543c30687a662cdae8e97abf6ec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad3cc1cb6ac38acfe62df075ccc0744e12da21788fcbf602d8a3cfd3038f13b3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "898a5b3880cee5e6210ec16f104a0f9b0e7610f58f8cc6948e99197dd08d02d1"
  end

  depends_on "sbt" => :build
  depends_on "astgen"
  depends_on "coreutils"
  depends_on "openjdk@25"
  depends_on "php"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    system "sbt", "--server", "stage"

    cd "joern-cli/target/universal/stage" do
      rm(Dir["**/*.bat"])
      libexec.install Pathname.pwd.children
    end

    # Remove incompatible pre-built binaries
    os = OS.mac? ? "macos" : OS.kernel_name.downcase
    astgen_suffix = Hardware::CPU.intel? ? [os] : ["#{os}-#{Hardware::CPU.arch}", "#{os}-arm"]
    astgen_suffix << "-mac" if OS.mac?
    libexec.glob("frontends/*/bin/astgen/*").each do |f|
      f.unlink unless f.basename.to_s.end_with?(*astgen_suffix)
    end

    # Special case for `SwiftAstGen`
    deuniversalize_machos libexec/"frontends/swiftsrc2cpg/bin/astgen/SwiftAstGen-mac" if OS.mac?

    libexec.children.select { |f| f.file? && f.executable? }.each do |f|
      (bin/f.basename).write_env_script f, Language::Java.overridable_java_home_env("25")
    end
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      void print_number(int x) {
        std::cout << x << std::endl;
      }

      int main(void) {
        print_number(42);
        return 0;
      }
    CPP

    assert_match "Parsing code", shell_output("#{bin}/joern-parse test.cpp")
    assert_path_exists testpath/"cpg.bin"
  end
end
