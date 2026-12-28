class AtomicQueue < Formula
  desc "C++14 lock-free queues"
  homepage "https://max0x7ba.github.io/atomic_queue/html/benchmarks.html"
  url "https://github.com/max0x7ba/atomic_queue/archive/refs/tags/v1.9.5.tar.gz"
  sha256 "8844504a72c8c11ff645a12f0696a8d3bc47202f5f06b555195355f4ca0e429a"
  license "MIT"

  bottle do
    manifest_sha256 "86674d03fb807895ca8c936abe64b1d557a306c23b6aa214fa94ab0c241456f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eee17444a6d51864fe6e096b79f0f48161f540588234bf4f3df0df88a6f0e7f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eee17444a6d51864fe6e096b79f0f48161f540588234bf4f3df0df88a6f0e7f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eee17444a6d51864fe6e096b79f0f48161f540588234bf4f3df0df88a6f0e7f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fee904f04fca9ca01d8e008d8ceaa0cffae03bbadb75529234557d5c5eb25918"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fee904f04fca9ca01d8e008d8ceaa0cffae03bbadb75529234557d5c5eb25918"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :test

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dtests=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <cassert>
      #include <memory>
      #include <atomic_queue/atomic_queue.h>

      int main() {
          using QueueT = atomic_queue::AtomicQueueB2<int, std::allocator<int>, true, true, true>;
          auto queue = QueueT(64);
          queue.push(5);
          assert(queue.was_size() == 1);
          assert(queue.pop() == 5);
          return 0;
      }
    CPP

    flags = shell_output("pkgconf --cflags --libs atomic_queue").chomp.split
    system ENV.cxx, "test.cpp", "-o", "test", "-std=c++14", *flags
    system "./test"
  end
end
