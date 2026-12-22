class Julia < Formula
  desc "Fast, Dynamic Programming Language"
  homepage "https://julialang.org/"
  # Use the `-full` tarball to avoid having to download during the build.
  url "https://github.com/JuliaLang/julia/releases/download/v1.13.5/julia-1.13.5-full.tar.gz"
  sha256 "bb3b574b1641c2889600863ee0182c31d2888eec27901471725090f08b1fd98e"
  license all_of: ["MIT", "BSD-3-Clause", "Apache-2.0", "BSL-1.0"]
  revision 1
  compatibility_version 1
  head "https://github.com/JuliaLang/julia.git", branch: "master"

  # Upstream creates GitHub releases for both stable and LTS versions, so the
  # "latest" release on GitHub may be an LTS version instead of a "stable"
  # version. This checks the first-party download page, which links to the
  # `stable` tarballs from the newest releases on GitHub.
  livecheck do
    url "https://julialang.org/downloads/manual-downloads/"
    regex(/href=.*?julia[._-]v?(\d+(?:\.\d+)+)[._-]full\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "03a47ce61ea45320354ca905c9f1463b4ac4d517d985ca6e6bab5b849ade9d31"
    sha256 cellar: :any, arm64_golden_gate: "da3c3b539b1664b9d9efd4c6639ba889118530dcc167a3f11594ed4ece068479"
    sha256 cellar: :any, arm64_tahoe:       "af6cc4ce658291f867a599d445c612dcf9d60bf95918f6e69fbdb8cd414b4187"
    sha256 cellar: :any, arm64_sequoia:     "7afbada57b1df3ca2224893428cb11bc5360f772ca43c76c50790984d60b7067"
    sha256 cellar: :any, arm64_linux:       "361bcb14d2af09e6b47c428313ae6c10dfeba5abc44a01ce9544266345c95972"
    sha256 cellar: :any, x86_64_linux:      "6409ac1951dcf679b4a4729b4f41d62e179ab767ea456c0ccc5c2b56c77af19c"
  end

  depends_on "cmake" => :build # Needed to build LLVM

  depends_on "ca-certificates" => :no_linkage
  depends_on "curl"
  depends_on "gcc" # for gfortran
  depends_on "gmp" => :no_linkage
  depends_on "libblastrampoline" => :no_linkage
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/JuliaLang/julia/issues/66210
  depends_on "libnghttp2" => :no_linkage
  depends_on "libssh2" => :no_linkage
  depends_on "mpfr" => :no_linkage
  depends_on "openblas64" => :no_linkage
  depends_on "openlibm" => :no_linkage
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "sevenzip"
  depends_on "suite-sparse"
  depends_on "utf8proc"
  depends_on "zstd"

  uses_from_macos "perl" => :build
  uses_from_macos "python" => :build
  uses_from_macos "ncurses" # for terminfo

  on_linux do
    depends_on "patchelf" => :build
    depends_on "lz4"
    depends_on "xz"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "juliaup", because: "both install `julia` binaries"

  # Apply open PR to fix up install names to avoid build path
  patch do
    url "https://github.com/JuliaLang/julia/commit/a60153ef1ecf6928f1962bb557313489e00d8f59.patch?full_index=1"
    sha256 "adba308fd9e3165c3d1c964ac7c659936347ff62e0eb60d406bbf4f21d9a5941"
    type :backport
    resolves "https://github.com/JuliaLang/julia/pull/63376"
  end

  # Symlink system zstd into libexec so `make install` works with `USE_SYSTEM_ZSTD=1`
  patch do
    url "https://github.com/JuliaLang/julia/commit/c3eba74c6a7506b3651d3478a69d2e3cd67a4627.patch?full_index=1"
    sha256 "cce58a5d6a0313c9d6dbf4455b7b11c7734a24025bdf4483dc308b49567fa1a0"
    type :backport
    resolves "https://github.com/JuliaLang/julia/issues/63100"
  end

  def install
    # Avoid build failure for LLVM benchmarks when building with GCC
    inreplace "deps/llvm.mk", /-DLLVM_ENABLE_LIBEDIT=OFF$/, "\\0 -DLLVM_INCLUDE_BENCHMARKS=OFF"

    if OS.linux?
      # TODO: Remove once upstream preserves GCC's linker script.
      # https://github.com/JuliaLang/julia/issues/63546
      inreplace "deps/csl.mk", <<~OLD, <<~NEW
        install-csl: $(build_shlibdir)/libgcc_s.$(SHLIB_EXT)
        $(build_shlibdir)/libgcc_s.$(SHLIB_EXT): $(build_shlibdir)/$(call versioned_libname,libgcc_s,1)
        \tln -sf $(call versioned_libname,libgcc_s,1) $@
      OLD
        $(eval $(call copy_csl,libgcc_s.$(SHLIB_EXT)))
      NEW

      # TODO: Remove once upstream recognizes symlinked loader paths.
      # https://github.com/JuliaLang/julia/issues/63545
      inreplace "base/linking.jl", "        occursin(re, p) && return p",
                                 "        occursin(re, p) && return p\n        " \
                                 "isfile(p) && occursin(re, realpath(p)) && return p"
    end

    # Build documentation available at
    # https://github.com/JuliaLang/julia/blob/v#{version}/doc/src/devdocs/build/build.md
    args = %W[
      prefix=#{prefix}
      sysconfdir=#{etc}
      LOCALBASE=#{HOMEBREW_PREFIX}
      PYTHON=python3
      USE_BINARYBUILDER=0
      USE_SYSTEM_BLAS=1
      USE_SYSTEM_CSL=1
      USE_SYSTEM_CURL=1
      USE_SYSTEM_GMP=1
      USE_SYSTEM_LAPACK=1
      USE_SYSTEM_LIBBLASTRAMPOLINE=1
      USE_SYSTEM_LIBGIT2=1
      USE_SYSTEM_LIBSSH2=1
      USE_SYSTEM_LIBSUITESPARSE=1
      USE_SYSTEM_MPFR=1
      USE_SYSTEM_NGHTTP2=1
      USE_SYSTEM_OPENLIBM=1
      USE_SYSTEM_OPENSSL=1
      USE_SYSTEM_P7ZIP=1
      USE_SYSTEM_PATCHELF=1
      USE_SYSTEM_PCRE=1
      USE_SYSTEM_UTF8PROC=1
      USE_SYSTEM_ZLIB=1
      USE_SYSTEM_ZSTD=1
      VERBOSE=1
      LIBBLAS=-lopenblas64_
      LIBBLASNAME=libopenblas64_
      LIBLAPACK=-lopenblas64_
      LIBLAPACKNAME=libopenblas64_
      USE_BLAS64=1
      WITH_TERMINFO=0
    ]

    build_user = tap&.user || "unknown user"
    args << "TAGGED_RELEASE_BANNER=Built by #{build_user} (v#{pkg_version})"
    if OS.mac?
      args << "MACOSX_DEPLOYMENT_TARGET=#{MacOS.version}"
      # `-force_load` takes an archive path, so pass the `-lutf8proc` of `USE_SYSTEM_UTF8PROC` through as-is
      args << "whole_archive=$(if $(filter -l%,$(1)),$(1),-Xlinker -force_load $(1))"
    end

    # Set MARCH and JULIA_CPU_TARGET to ensure Julia works on machines we distribute to.
    # https://github.com/JuliaLang/julia/blob/master/doc/src/devdocs/build/distributing.md#target-architectures
    march = ENV["HOMEBREW_OPTFLAGS"].to_s[/-march=(\S+)/, 1]
    args << "MARCH=#{march}" if march

    # Values adapted from https://github.com/JuliaCI/julia-buildkite/blob/main/utilities/build_envs.sh
    cpu_targets = %w[generic]
    if Hardware::CPU.arm?
      if OS.mac?
        # For Apple Silicon, we don't care about other hardware
        cpu_targets << "apple-m1,clone_all"
      else
        cpu_targets += %w[cortex-a57
                          thunderx2t99
                          carmel,clone_all
                          apple-m1,base(3)
                          neoverse-512tvb,-rand,-fpac,base(3)]
      end
    end
    if Hardware::CPU.intel?
      cpu_targets += %w[sandybridge,-xsaveopt,clone_all
                        haswell,-rdrnd,base(1)
                        x86-64-v4,-rdrnd,base(1)]
    end
    args << "JULIA_CPU_TARGET=#{cpu_targets.join(";")}"

    # Parallel sysimage shards each hold a full copy of the module, which runs the builder out of memory
    ENV["JULIA_IMAGE_THREADS"] = "1" if OS.linux? && Hardware::CPU.arm?

    gcclibdir = formula_opt_lib("gcc")/"gcc/current"
    ENV.append "LDFLAGS", "-Wl,-rpath,#{lib}/julia"
    if OS.mac?
      # Help Julia find keg-only or unlinked dependencies
      deps.required.map(&:opt_lib).select(&:directory?).each do |libdir|
        ENV.append "LDFLAGS", "-Wl,-rpath,#{libdir}"
      end

      ENV.append "LDFLAGS", "-Wl,-rpath,#{gcclibdir}"
      # List these two last, since we want keg-only libraries to be found first
      ENV.append "LDFLAGS", "-Wl,-rpath,#{HOMEBREW_PREFIX}/lib"
      ENV.append "LDFLAGS", "-Wl,-rpath,/usr/lib" # Needed to find macOS zlib.
      ENV["SDKROOT"] = MacOS.sdk_path
    end

    # Remove library versions from nghttp2_jll and others
    # https://gitlab.archlinux.org/archlinux/packaging/packages/julia/-/blob/main/julia-hardcoded-libs.patch
    stdlib_deps = %w[nghttp2 LibGit2 OpenLibm SuiteSparse OpenSSL]
    stdlib_deps.each do |dep|
      inreplace "stdlib/#{dep}_jll/src/#{dep}_jll.jl" do |s|
        s.gsub!(/lib(\w+)(\.\d+)*\.dylib/, "lib\\1.dylib")
        s.gsub!(/lib(\w+)\.so(\.\d+)*/, "lib\\1.so")
      end
    end

    # Make Julia use a CA cert from `ca-certificates`
    (buildpath/"usr/share/julia").install_symlink Formula["ca-certificates"].pkgetc/"cert.pem"

    system "make", *args, "install"
    if OS.linux?
      # Replace symlinks referencing Cellar paths with ones using opt paths
      deps.reject(&:build?).map(&:opt_lib).each do |libdir|
        libdir.glob(shared_library("*")) do |so|
          next unless (lib/"julia"/so.basename).exist?

          ln_sf so.relative_path_from(lib/"julia"), lib/"julia"
        end
      end

      # Remove debug testing library which causes EOFError when parsing ELF
      rm lib/"julia/libccalltest.so.debug" if Hardware::CPU.arm?
    end

    # Create copies of the necessary gcc libraries in `buildpath/"usr/lib"`
    system "make", "-C", "deps", "USE_SYSTEM_CSL=1", "install-csl"
    # Install gcc library symlinks where Julia expects them
    gcclibdir.glob(shared_library("*")) do |so|
      next unless (buildpath/"usr/lib"/so.basename).exist?

      # Use `ln_sf` instead of `install_symlink` to avoid referencing
      # gcc's full version and revision number in the symlink path
      if OS.linux? && so.basename.to_s == "libgcc_s.so"
        # Keep the runtime alias loadable; GCC's unversioned file is a linker script.
        ln_sf "libgcc_s.so.1", lib/"julia"/so.basename
      else
        ln_sf so.relative_path_from(lib/"julia"), lib/"julia"
      end
    end

    # Keep Julia's CA cert in sync with ca-certificates'
    pkgshare.install_symlink Formula["ca-certificates"].pkgetc/"cert.pem"
  end

  test do
    args = %W[
      --startup-file=no
      --history-file=no
      --project=#{testpath}
      --procs #{ENV.make_jobs}
    ]

    assert_equal "4", shell_output("#{bin}/julia #{args.join(" ")} --print '2 + 2'").chomp

    system bin/"julia", *args, "--eval", 'using Pkg; Pkg.add("Example")'

    # Check that Julia can load libraries in lib/"julia".
    # Most of these are symlinks to Homebrew-provided libraries.
    # This also checks that these libraries can be loaded even when
    # the symlinks are broken (e.g. by version bumps).
    libs = (lib/"julia")
           .glob(shared_library("*"))
           .map { |library| library.basename.to_s }
           .reject do |name|
             name.start_with?("sys", "libjulia-internal", "libccalltest")
           end

    (testpath/"library_test.jl").write <<~JULIA
      using Libdl
      libraries = #{libs}
      for lib in libraries
        handle = dlopen(lib)
        @assert dlclose(handle) "Unable to close $(lib)!"
      end
    JULIA
    system bin/"julia", *args, "library_test.jl"

    with_env(CI: nil) do
      # Julia writes JSON reports beside its test sources.
      cp_r pkgshare/"test", testpath/"test"
      system bin/"julia", *args, testpath/"test/runtests.jl", "--buildroot=#{pkgshare}", "core"
    end

    # Check that Julia can load stdlibs that load non-Julia code.
    # Most of these also check that Julia can load Homebrew-provided libraries.
    jlls = %w[
      MPFR_jll SuiteSparse_jll Zlib_jll OpenLibm_jll
      nghttp2_jll LibGit2_jll GMP_jll
      OpenBLAS_jll CompilerSupportLibraries_jll dSFMT_jll LibUV_jll
      LibSSH2_jll LibCURL_jll libLLVM_jll PCRE2_jll
    ]
    system bin/"julia", *args, "--eval", "using #{jlls.join(", ")}"
  end
end
