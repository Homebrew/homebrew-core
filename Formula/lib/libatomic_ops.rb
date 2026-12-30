class LibatomicOps < Formula
  desc "Implementations for atomic memory update operations"
  homepage "https://github.com/bdwgc/libatomic_ops/"
  url "https://github.com/bdwgc/libatomic_ops/releases/download/v7.10.2/libatomic_ops-7.10.2.tar.gz"
  sha256 "f42f07e6ebe9ae10d36ba234bfa233c9f8d46f54b0298956ee373b42baaac6e8"
  license all_of: [
    "MIT",
    "Boehm-GC",         # include/atomic_ops/sysdeps/gcc/
    "GPL-2.0-or-later", # lib/libatomic_ops_gpl.*
  ]
  head "https://github.com/bdwgc/libatomic_ops.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6e1c9f4aaba11aa09716c17852eb3975c433b517f1e49c6ded3502c0750ed7f5"
    sha256 cellar: :any, arm64_golden_gate: "3a45e0f8dc53334edd584c403dc55e1cade337e4edf553cb8dcc89a9e154a27b"
    sha256 cellar: :any, arm64_tahoe:       "e801a602bfd1118afe1145a82c7304b6830ff251634b677c4837835a01aac969"
    sha256 cellar: :any, arm64_sequoia:     "50bfc97ef56fce7a7ccd1a43fcb81b41708970c271e7b4141fab16284a168cd8"
    sha256 cellar: :any, arm64_linux:       "8467d93e032d78ef7b2433b2ae21e5138c41b4569b9f4aaddb403a13b97aa7a2"
    sha256 cellar: :any, x86_64_linux:      "1b7df5b03f92880d67725aa1e45999543b29044a7bff0d5c085f5a04f58448f6"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DAO_BUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-Dbuild_tests=ON",
                    *std_cmake_args,
                    "-DBUILD_TESTING=ON" # Pass this last to override `std_cmake_args`
    system "cmake", "--build", "build"
    system "ctest", "--test-dir", "build",
                    "--parallel", ENV.make_jobs,
                    "--rerun-failed",
                    "--output-on-failure"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <string.h>
      #include <atomic_ops.h>

      typedef struct {
        AO_uintptr_t next; /* must be first */
        int value;
      } node_t;

      int main(void) {
        volatile AO_t counter = 0;
        AO_t old = AO_fetch_and_add1(&counter);
        AO_fetch_and_add(&counter, 41);
        int swapped = AO_compare_and_swap(&counter, 42, 100);
        int not_swapped = AO_compare_and_swap(&counter, 42, 200);
        printf("counter: %lu old: %lu cas: %d %d\\n", (unsigned long)AO_load(&counter),
               (unsigned long)old, swapped, not_swapped);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs atomic_ops").chomp.split
    system ENV.cc, "test.c", *flags, "-o", "test"
    assert_equal <<~EOS, shell_output("./test")
      counter: 100 old: 0 cas: 1 0
    EOS
  end
end
