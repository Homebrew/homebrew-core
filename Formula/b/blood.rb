class Blood < Formula
  desc "Self-hosting systems programming language"
  homepage "https://blood-lang.org"
  url "https://github.com/anomalyco/blood/archive/refs/tags/v0.0.30.tar.gz"
  sha256 "29e0f3b40f6ef090eb334f1909a25c95c7194065a64277b2a367e8b742040b26"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # jsdiff, Zstandard
    "SunPro",       # FDLIBM
    "Unicode-3.0",  # Unicode data tables
    "Apache-2.0" => { with: "LLVM-exception" }, # Dragonbox
  ]

  bottle do
    manifest_sha256 "79daf40cd28cc242bd7ecbf0096ddc1d68114e7c00c69eb5326beacf7efe9281"
    sha256 arm64_golden_gate: "564ff1c87c5b2631b67976108026375a49da01f945d6ff6fb09b3bd164582538"
    sha256 arm64_tahoe:       "72319b73b2a750db0cce9e614577238d6f5c9cb786c5802b88a2339ef7d2798a"
    sha256 arm64_sequoia:     "6968995f0827caf4b20549b85c3115c04a01ee920d85bb37b4b4686a7371c2e7"
    sha256 arm64_linux:       "7d3a02694dcdf024c1ca8f6a3ff7cfb73092d4a1ac202db8a5d12de047243478"
    sha256 x86_64_linux:      "a006e04cc35e778fea2fa6390685d627841bc4339a72391e3c9270cf44c5c8a7"
  end

  uses_from_macos "llvm" # Clang compiles and links everything `blood` builds

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
  end

  fails_with :clang do
    build 1699
    cause "needs Apple Clang 17 or newer"
  end

  fails_with :gcc do
    cause "blood only drives Clang"
  end

  # Each release is built by the previous one, pinned in
  # https://github.com/anomalyco/blood/blob/v#{version}/.github/release/seed.json
  resource "bootstrap" do
    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/blood/refs/tags/v#{LATEST_VERSION}/.github/release/seed.json"
      strategy :json do |json|
        json["tag"]&.delete_prefix("v")
      end
    end

    on_macos do
      on_arm do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-macos-arm64.tar.gz"
        sha256 "f9d08c66232ecf20ac9b57653e9556fd1f21e956e72cae2ba7cf829e303e7e86"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-arm64.tar.gz"
        sha256 "7d89c373b932ae318c022644e7101fa9a2cd792ff293e76012c19abcc5b51025"
      end
      on_intel do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-x86_64.tar.gz"
        sha256 "9b79537d6096747979ea1d63d92a14aacd4a041ab8e1b4c6e8e74329ab421083"
      end
    end
  end

  deny_network_access!

  def install
    bootstrap = resource("bootstrap")
    bootstrap_tag = JSON.parse(File.read(".github/release/seed.json"))["tag"]
    odie "Update bootstrap to #{bootstrap_tag}!" if bootstrap_tag != "v#{bootstrap.version}"
    bootstrap.stage(buildpath/"bootstrap")

    ENV.O3
    ENV["BLOOD_CC"] = ENV.cc # also avoids opportunistic use of libLLVM
    ENV["BLOOD_DIRECT_LD"] = "0" # link with the compiler shim
    ENV["BLOOD_JOBS"] = ENV.make_jobs.to_s
    ENV["BLOOD_STD_STORE"] = "0" # build the standard library from source

    args = []
    if OS.linux?
      # Default is `-march=x86-64-v3` on x86_64 and `-march=armv8.2-a+dotprod+lse` on arm64
      ENV["BLOOD_CPU"] = "generic"
      # The sealed standard library is tied to the compiler's build ID. Without one it
      # is tied to a hash of the whole file, which changes when pouring a bottle.
      args << "--symbols"
    end

    # The bootstrap workspace and cache are not allowed inside the source tree
    mktemp do
      ENV["BLOOD_CACHE_DIR"] = Pathname.pwd/"cache"
      system "sh", buildpath/"tools/stage-bootstrap-ws.sh", "workspace"
      cd "workspace" do
        system buildpath/"bootstrap/blood", "build", *args, "blood.drive.main", "-o", buildpath/"blood"
      end

      cd buildpath do
        system "strip", "blood" if OS.linux?
        system "./blood", "build", "bdev.main", "-o", "blood-dev"

        # Seal the standard library using the default flags and without our compiler shims, as
        # its objects are only used by builds with the same flags and must not need relocation.
        ENV.remove "PATH", Superenv.shims_path
        ENV.delete "BLOOD_CPU"
        system "./blood", "build", "--std-store", "std-store"
      end
    end

    system "sh", "tools/stage-compiler-share.sh", "--stage", "--root", buildpath, "--version", version.to_s,
                 "--bdev", buildpath/"blood-dev", "--share-out", buildpath/"share",
                 "--readme-out", buildpath/"README.release.md"

    bin.install "blood", "blood-dev"
    doc.install "THIRD-PARTY-NOTICES.md", "UNICODE-LICENSE.txt"
    pkgshare.install "std-store", *(buildpath/"share").children
  end

  test do
    system bin/"blood", "new", "hello"
    cd "hello" do
      assert_match "passed=1 failed=0", shell_output("#{bin}/blood test")
      system bin/"blood", "build", "hello.main", "-o", "hello"
      assert_equal "hello from hello\n", shell_output("./hello")
    end
  end
end
