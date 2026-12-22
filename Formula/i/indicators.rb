class Indicators < Formula
  desc "Activity indicators for modern C++"
  homepage "https://github.com/p-ranav/indicators"
  license "MIT"
  head "https://github.com/p-ranav/indicators.git", branch: "master"

  stable do
    url "https://github.com/p-ranav/indicators/archive/refs/tags/v2.3.tar.gz"
    sha256 "70da7a693ff7a6a283850ab6d62acf628eea17d386488af8918576d0760aef7b"

    patch do
      url "https://github.com/p-ranav/indicators/commit/525ce444f41e2002756241bde345d53a68986347.patch?full_index=1"
      sha256 "a9e5ccb73f031b6ae1b28e6f3e1831477d34d752857819081ed35f22c29f2069"
      type :backport
      resolves "https://github.com/p-ranav/indicators/pull/124"
    end
  end

  bottle do
    rebuild 2
    manifest_sha256 "ccf32b3f070fc39f8fa746cda6e275c60127ebfac51889eaddc9aea0116d1610"
    sha256 cellar: :any_skip_relocation, all: "c13c307278c092bb3b98d84a4c22591c31b8ddcd121b6abc244833661eed1302"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <indicators/cursor_control.hpp>
      #include <indicators/progress_bar.hpp>
      #include <vector>
      int main() {
        using namespace indicators;
        show_console_cursor(false);
        indicators::ProgressBar p;
        p.set_option(option::BarWidth{0});
        p.set_option(option::PrefixText{"Brewing... "});
        p.set_option(option::Start{""});
        p.set_option(option::Fill{""});
        p.set_option(option::Lead{""});
        p.set_option(option::Remainder{""});
        p.set_option(option::End{""});
        p.set_option(option::ForegroundColor{indicators::Color::white});
        p.set_option(option::ShowPercentage{false});
        p.set_option(
            option::FontStyles{std::vector<indicators::FontStyle>{indicators::FontStyle::bold}});
        auto job = [&p]() {
          while (true) {
            p.set_option(
                option::PrefixText{"Brewing... " + std::to_string(p.current()) + "% "});
            if (p.current() + 1 > 100)
              p.set_option(option::PrefixText{"Brewing... Done"});
            p.tick();
            if (p.is_completed()) {
              break;
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
          }
        };
        std::thread thread(job);
        thread.join();
        show_console_cursor(true);
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++11", "-I#{include}", "-o", "test"
    output = shell_output("./test")

    assert_equal output.scan(/(?=Brewing...)/).count, 100
    100.times do |n|
      assert_match "#{n}%", output
    end
  end
end
