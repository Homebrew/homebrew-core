class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.696.tar.gz"
  sha256 "81791c764fe0b906b4d51fd883b7a42a344b4296fa2afd8de59d52ffa61d085f"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "9d3e29a0fe5597b6c8515fbda5ab8b4e93fb7618aa9377deac1d367bd327299c"
    sha256                               arm64_golden_gate: "a04d6be437c30c2ace0d402dadef3e9e183281d86ab3a039b3bf621f0fa8ada2"
    sha256                               arm64_tahoe:       "a04d6be437c30c2ace0d402dadef3e9e183281d86ab3a039b3bf621f0fa8ada2"
    sha256                               arm64_sequoia:     "a04d6be437c30c2ace0d402dadef3e9e183281d86ab3a039b3bf621f0fa8ada2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a3a660c523c151f46dd6a4d463e0e4dedf708338bb4f93e5e21a2915a1872424"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "72b8f0c7f5d65f2d7aa231bd2e3c55ac42571629bf6a36e02ed0389df61abdcd"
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
