class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.700.tar.gz"
  sha256 "d09c3754e0d5eb3be4df6765a59a20e67e5aa7f2c294e8526e6bca70c6e93bea"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "765ea69fbe6b45bd4f1698473aa2606d446c6950f345d07d251a49553682a14d"
    sha256                               arm64_golden_gate: "5900a4869c4f1ac9f92391799ba20c367dd2a17354a601ac27a13bd3ac67e0ca"
    sha256                               arm64_tahoe:       "03459ac2b89b6113a0eacd1e6b2ccdd4f45c3d138645c2f1881f6ba97dd4422a"
    sha256                               arm64_sequoia:     "d5af5962115cf6e0847242872d91188c94facaf458864484302b6b994494e176"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "220b0e125fd19ee48880986c912d27c4fd5256e736bdc24d96d45e542a6221bf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6bce16f0570ca687f5ab268bee6414bb96f22a121a781589d97e460b96016e45"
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
