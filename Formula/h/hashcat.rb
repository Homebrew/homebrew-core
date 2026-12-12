class Hashcat < Formula
  desc "World's fastest and most advanced password recovery utility"
  homepage "https://hashcat.net/hashcat/"
  url "https://hashcat.net/files/hashcat-8.1.0.tar.gz"
  mirror "https://github.com/hashcat/hashcat/archive/refs/tags/v8.1.0.tar.gz"
  sha256 "df61912cf9d94dd336af9349a864716761fd9ecb3a807e2f0ac56c1b36a3309c"
  license all_of: [
    "MIT",
    "LZMA-SDK-9.22", # deps/LZMA-SDK/
    :public_domain,  # include/sort_r.h
  ]
  version_scheme 1
  head "https://github.com/hashcat/hashcat.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?hashcat[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "af601b269118c3bc851770d9688fb9e4b0b757cb720fec3e49d6ab843e9a2f70"
    sha256 arm64_golden_gate: "aab71ad80446dfa6c5c24c2e25be49dbd1501c4e2a8ef7f0917e92eab42a4d81"
    sha256 arm64_tahoe:       "ba85fb3ae583040d012a7950a40b3bfa4741864d2f226d53bfc3b068c0e49e2a"
    sha256 arm64_sequoia:     "69619ce1a12d74e5d28d1d3f6ff475a88ddee431014ed63e7b99fa39f20d3418"
    sha256 arm64_linux:       "99014eff4b8ed1f44e568d16aef3fe223b889b8646ff6d026743fa5961224466"
    sha256 x86_64_linux:      "2321386d50c21ab63cf664f8e731a43a7b0482fc1fb6cf4392250f55b5b72ffb"
  end

  uses_from_macos "python"

  on_macos do
    depends_on "gnu-sed" => :build
  end

  on_linux do
    depends_on "opencl-headers" => :build
    depends_on "opencl-icd-loader"
    depends_on "pocl"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    rm_r buildpath/"deps/OpenCL-Headers"
    # The ZC706 bootloader is board firmware, so retain its redistribution notices.
    (buildpath/"docs/license_libs").each_child do |dep|
      rm(dep) unless %w[SSE2NEON LZMA XILINX_FSBL].any? { |dep_name| dep.basename.to_s.start_with?(dep_name) }
    end

    args = %W[
      CC=#{ENV.cc}
      COMPTIME=#{ENV["SOURCE_DATE_EPOCH"]}
      PREFIX=#{prefix}
      USE_SYSTEM_OPENCL=1
    ]
    system "make", *args
    system "make", "install", *args
    mv bin/"hashcat", bin/"hashcat_bin"
    (bin/"hashcat").write_env_script bin/"hashcat_bin", XDG_DATA_HOME: share
  end

  test do
    ENV["XDG_CACHE_HOME"] = testpath
    ENV["XDG_DATA_HOME"] = testpath
    (testpath/"hashcat").mkpath

    # OpenCL is not supported on virtualized arm64 macOS
    no_opencl = OS.mac? && Hardware::CPU.virtualized?

    args = %w[
      --benchmark
      --hash-type=0
      --workload-profile=2
    ]
    args << (no_opencl ? "--backend-ignore-opencl" : "--opencl-device-types=1,2")
    # Metal fails to find included kernel headers on current macOS, https://github.com/hashcat/hashcat/issues/4968
    args << "--backend-ignore-metal" if OS.mac?

    if no_opencl
      no_platform_message = "No OpenCL, Metal, HIP or CUDA compatible platform found"
      assert_match no_platform_message, shell_output("#{bin}/hashcat_bin #{args.join(" ")} 2>&1", 255)
    else
      assert_match "Hash-Mode 0 (MD5)", shell_output("#{bin}/hashcat_bin #{args.join(" ")}")
    end

    assert_match version.to_s, shell_output("#{bin}/hashcat_bin --version")
  end
end
