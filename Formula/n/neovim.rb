class Neovim < Formula
  desc "Ambitious Vim-fork focused on extensibility and agility"
  homepage "https://neovim.io/"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/neovim/neovim.git", branch: "master"

  stable do
    url "https://github.com/neovim/neovim/archive/refs/tags/v0.13.0.tar.gz"
    sha256 "1f2ca24d1286b611400d6db83edf46d98d67c0a52fa67d17929d5af3436e55e3"

    # Keep resources updated according to:
    # https://github.com/neovim/neovim/blob/v#{version}/cmake.deps/deps.txt

    # TODO: Consider shipping these as separate formulae instead. See discussion at
    #       https://github.com/orgs/Homebrew/discussions/3611
    # NOTE: The `fetch` method assumes that the parser name follows the final `-`.
    #       Please name the resources accordingly.
    resource "tree-sitter-c" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-c/archive/refs/tags/v0.24.3.tar.gz"
      sha256 "5dfc26299754bfec28fc91db880a16b32c67be28eef728222978b5ae923a00f7"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-c/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-diff" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-diff/archive/refs/tags/v0.2.0.tar.gz"
      sha256 "6092f7fd11e186d96d3c130fdbe8d03cfc426ee9cc62cf4a2112571b1b0372e6"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-diff/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-lua" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-lua/archive/refs/tags/v0.5.0.tar.gz"
      sha256 "cf01b93f4b61b96a6d27942cf28eeda4cbce7d503c3bef773a8930b3d778a2d9"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-lua/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-vim" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-vim/archive/refs/tags/v0.8.1.tar.gz"
      sha256 "93cafb9a0269420362454ace725a118ff1c3e08dcdfdc228aa86334b54d53c2a"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-vim/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-vimdoc" do
      url "https://github.com/neovim/tree-sitter-vimdoc/archive/refs/tags/v4.3.0.tar.gz"
      sha256 "4c46119abf86fcb29bc66878eb9a37666a936589769bea2b76308cd2119dfaf5"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/neovim/tree-sitter-vimdoc/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-query" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-query/archive/refs/tags/v0.8.0.tar.gz"
      sha256 "c2b23b9a54cffcc999ded4a5d3949daf338bebb7945dece229f832332e6e6a7d"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-query/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end

    resource "tree-sitter-markdown" do
      url "https://github.com/tree-sitter-grammars/tree-sitter-markdown/archive/refs/tags/v0.5.4.tar.gz"
      sha256 "481ce2c1cce7b1130bc8455c186052bd0fa461f1ff488666994c6a3da7fca2ac"

      livecheck do
        url "https://raw.githubusercontent.com/neovim/neovim/refs/tags/v#{LATEST_VERSION}/cmake.deps/deps.txt"
        regex(%r{https://github\.com/tree-sitter-grammars/tree-sitter-markdown/archive/v?(\d+(?:\.\d+)+)\.tar\.gz}i)
      end
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "06a636e8658e024eece944d615f87e65b452b5ca690d75a04a0488b1bc238946"
    sha256 arm64_golden_gate: "4c594724a4ba407d575a0c488d97fbb5b434f28595692e46f759d0d59d7f9557"
    sha256 arm64_tahoe:       "10033b27ae5c6d181c1b0f9932e34f9ccfe97c278ffb18b7e20c5baacb9df937"
    sha256 arm64_sequoia:     "16be1d7077a96addf03f5f83a2d62a87450c603b0b3b3946761305023da1fdb6"
    sha256 arm64_linux:       "100f3fcea2cbabd4f8dbef797b592fbcdf16662a17c5b1ebda33acdf5f5834dc"
    sha256 x86_64_linux:      "b59cc707eeed632c2ffac5f8e850fd8fc09b0da483a265dcbeff5133ebaf512f"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "libuv"
  depends_on "lpeg"
  depends_on "luajit"
  depends_on "luv"
  depends_on "tree-sitter"
  depends_on "unibilium"
  depends_on "utf8proc"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def fetch
    resources.each do |r|
      grammar = r.name.split("-").last
      r.stage(buildpath/"deps-build/build/src/treesitter_#{grammar}")
    end

    (buildpath/"fetch-parsers.cmake").write <<~CMAKE
      set_property(DIRECTORY PROPERTY EP_STEP_TARGETS download)
      cmake_language(DEFER CALL get_property targets DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
      cmake_language(DEFER CALL list FILTER targets INCLUDE REGEX "-download$")
      cmake_language(DEFER CALL add_custom_target download DEPENDS ${targets})
    CMAKE
    use_existing_source = build.stable? ? "ON" : "OFF"
    system "cmake", "-S", "cmake.deps", "-B", "deps-build",
                    "-DUSE_BUNDLED=OFF", "-DUSE_BUNDLED_TS_PARSERS=ON", "-DCMAKE_TLS_VERIFY=ON",
                    "-DUSE_EXISTING_SRC_DIR=#{use_existing_source}",
                    "-DCMAKE_PROJECT_INCLUDE=#{buildpath}/fetch-parsers.cmake", *std_cmake_args
    system "cmake", "--build", "deps-build", "--target", "download"
  end

  def install
    system "cmake", "--build", "deps-build"
    (lib/"nvim/parser").install (buildpath/"deps-build/usr/lib/nvim/parser").children

    # Point system locations inside `HOMEBREW_PREFIX`.
    inreplace "src/nvim/os/stdpaths.c" do |s|
      s.gsub! "/etc/xdg/", "#{etc}/xdg/:\\0"

      if HOMEBREW_PREFIX.to_s != HOMEBREW_DEFAULT_PREFIX
        s.gsub! "/usr/local/share/:/usr/share/", "#{HOMEBREW_PREFIX}/share/:\\0"
      end
    end

    # Replace `-dirty` suffix in `--version` output with `-Homebrew`.
    inreplace "cmake/GenerateVersion.cmake", "--dirty", "--dirty=-Homebrew"

    system "cmake", "-S", ".", "-B", "build",
                    "-DLUV_LIBRARY=#{formula_opt_lib("luv")}/#{shared_library("libluv")}",
                    "-DLIBUV_LIBRARY=#{formula_opt_lib("libuv")}/#{shared_library("libuv")}",
                    "-DLPEG_LIBRARY=#{formula_opt_lib("lpeg")}/#{shared_library("liblpeg")}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    refute_match "dirty", shell_output("#{bin}/nvim --version")
    (testpath/"test.txt").write("Hello World from Vim!!")
    system bin/"nvim", "--headless", "-i", "NONE", "-u", "NONE",
                       "+s/Vim/Neovim/g", "+wq", "test.txt"
    assert_equal "Hello World from Neovim!!", (testpath/"test.txt").read.chomp
  end
end
