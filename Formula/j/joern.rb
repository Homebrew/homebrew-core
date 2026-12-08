class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.703.tar.gz"
  sha256 "fd791a4363d446e88a513f828ec3a59d8a98025ad8b84d2617f123146d943a0b"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e74a85f8af9a680c0c7e6c758cb9cf3a421f78d8426c0f7beba17e15f5fe3de5"
    sha256                               arm64_golden_gate: "c81b155b1967b36a717663d66f55ebe7e197b117571cbb6b03c35bb1ffd68c53"
    sha256                               arm64_tahoe:       "a8e14dffc49d9a441167645458a19230eb477f8cc3dc89a9cb23870c391cb536"
    sha256                               arm64_sequoia:     "f19ea56231f329db1143cada3afc8fe7c742e5d5f5c8a92b6f488e46b3bbb4bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc0fbcd0c2eacf38eafa7755400b5c077cecd6e716b26440479914135c1427d1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a35d20ada1a9eb10945d2d7c925b5f6544e9d706c4bf0d054db8ebba12aa0a3c"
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
