class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.45/cloudcosttree-darwin-arm64"
      sha256 "1aa36d057372fda1732bf9a2bedf0300ad7a235339e86a10fbec3018e273460c"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.45/cloudcosttree-darwin-amd64"
      sha256 "dddadff90489e27d9624216100bc8460309e7220da7651e727acfe6c457da151"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.45/cloudcosttree-linux-arm64"
      sha256 "585b2b9ba2dbe6e9633057bd7df85e1d74f5892914d78ff52506f79be37fd923"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.45/cloudcosttree-linux-amd64"
      sha256 "03a6413976d0b6bee6c0202bde436d4ce1555c5b7a68165e6368f95dc21d2478"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.45/prices.json"
    sha256 "7061b962c3ac5417df0165a15b1d70bdaa02ea0cf1502a349298303328d58686"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
