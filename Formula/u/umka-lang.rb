class UmkaLang < Formula
  desc "Statically typed embeddable scripting language"
  homepage "https://github.com/vtereshkov/umka-lang"
  url "https://github.com/vtereshkov/umka-lang/archive/refs/tags/v2.0.tar.gz"
  sha256 "73c00c93070fb009dd716f41780e53b5b52d3e77bbec45ae3aee82b828cc75ca"
  license "BSD-2-Clause"
  head "https://github.com/vtereshkov/umka-lang.git", branch: "master"

  bottle do
    manifest_sha256 "1224824e9e35598a3d6a304407b42888232cf31e1cc6610ca0275f38b5c60f5f"
    sha256 cellar: :any, arm64_golden_gate: "8a4a87580640732bafc6b6e1661cf5386b3ebe7bb745995f81455b42407ec7ce"
    sha256 cellar: :any, arm64_tahoe:       "c167ae64c3d8a1d261be796ae02fc60438d8f7017dd0847b5997a5cfd2b2eaae"
    sha256 cellar: :any, arm64_sequoia:     "985300cd2b7bddab094a80b717a0bccac2c91bb1759cea07be4a8fdbf709a154"
    sha256 cellar: :any, arm64_linux:       "c157610999f63691eb903f36241760215769edb277dd503c462e808fc2b3d3a7"
    sha256 cellar: :any, x86_64_linux:      "501a8b2acc53a56064e3942aee7c0c0aac4e29dc444dd044bed5b17f9d5dcf84"
  end

  deny_network_access!

  def install
    # Workaround to build on arm64 linux
    if OS.linux? && Hardware::CPU.arm?
      inreplace "Makefile" do |s|
        cflags = s.get_make_var("CFLAGS").split
        s.change_make_var! "CFLAGS", cflags.join(" ") if cflags.delete("-malign-double")
      end
    end

    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"hello.um").write <<~UMKA
      fn main() {
        printf("Hello Umka!")
      }
    UMKA

    assert_match "Hello Umka!", shell_output("#{bin}/umka #{testpath}/hello.um")

    (testpath/"test.c").write <<~'C'
      #include <stdio.h>
      #include <umka_api.h>

      int main(void) {
          printf("Umka version: %s\n", umkaGetVersion());
          return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lumka", "-o", "test"
    system "./test"
  end
end
