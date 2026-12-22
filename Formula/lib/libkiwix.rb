class Libkiwix < Formula
  desc "Common code base for all Kiwix ports"
  homepage "https://github.com/kiwix/libkiwix"
  url "https://github.com/kiwix/libkiwix/archive/refs/tags/15.0.0.tar.gz"
  sha256 "52bb7558f8988eaf5e9bffe63068ab573221c8cafe551e39d12e66c25f0dd373"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "ed552a8a962ae0dedcb6597e669655c1fe6978b60542e15c23f8777105f7994d"
    sha256 cellar: :any, arm64_golden_gate: "7ae4d66a3dcb7b3916f394313893637eff9d32ed92c784b2655ae19f0bde5fcf"
    sha256 cellar: :any, arm64_tahoe:       "d7cb6e659751e2e9d39cdf2fd23f47c437d65df462d1c1b1e643d77f6eb570f4"
    sha256 cellar: :any, arm64_sequoia:     "2eea7c0f74088a2e17e0e2765a7c7f32fb3481b05f0fdf661e8d17fb450eef26"
    sha256 cellar: :any, arm64_linux:       "55e48d63be939e58005bb520f5495607824355eec60423a60345f20d2b40d40d"
    sha256 cellar: :any, x86_64_linux:      "e6e9de82fe25a7eab75c51a82b27a5743db72ac86b1e3e6179ff2e49aca357bd"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "icu4c@79"
  depends_on "libmicrohttpd"
  depends_on "libzim"
  depends_on "pugixml"
  depends_on "xapian"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # TODO: separate as a new formula once upstream release a new tag
  resource "mustache" do
    url "https://github.com/kainjow/Mustache/archive/refs/tags/v4.1.tar.gz"
    sha256 "acd66359feb4318b421f9574cfc5a511133a77d916d0b13c7caa3783c0bfe167"
  end

  deny_network_access!

  def install
    resource("mustache").stage do
      (buildpath/"mustache").install "mustache.hpp"
    end

    ENV.append_to_cflags "-I#{buildpath}/mustache"

    system "meson", "setup", "build", "-Dwerror=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <kiwix/kiwix_config.h>
      #include <kiwix/library.h>
      #include <kiwix/manager.h>
      #include <iostream>

      int main() {
        std::cout << "libkiwix " << LIBKIWIX_VERSION << std::endl;

        // Verify Library creation and initial empty state
        auto lib = kiwix::Library::create();
        if (lib->getBookCount(true, true) != 0) return 1;

        // Parse an OPDS feed and verify book metadata is stored correctly
        const std::string opds = R"(
          <feed xmlns="http://www.w3.org/2005/Atom">
            <entry>
              <id>urn:uuid:test-id-001</id>
              <title>Test Book Title</title>
              <name>test_zim</name>
              <language>eng</language>
              <author><name>Test Creator</name></author>
              <articleCount>42</articleCount>
              <link rel="http://opds-spec.org/acquisition/open-access" href="https://example.com/test.zim" />
            </entry>
          </feed>)";

        kiwix::Manager manager(lib);
        if (!manager.readOpds(opds, "")) return 1;
        if (lib->getBookCount(true, true) != 1) return 1;

        kiwix::Book book = lib->getBookByIdThreadSafe("test-id-001");
        if (book.getTitle() != "Test Book Title") return 1;
        if (book.getCreator() != "Test Creator") return 1;
        if (book.getArticleCount() != 42) return 1;

        std::cout << "Library/Manager test passed" << std::endl;
        return 0;
      }
    CPP

    icu4c = Formula["icu4c@79"]
    system ENV.cxx, "test.cpp", "-std=c++17", "-o", "test", "-I#{include}", "-I#{icu4c.opt_include}",
                    "-L#{lib}", "-L#{icu4c.opt_lib}", "-lkiwix"

    output = shell_output("./test")
    assert_match "libkiwix #{version}", output
    assert_match "Library/Manager test passed", output
  end
end
