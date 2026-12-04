// SPDX-License-Identifier: MPL-2.0
#include "FaifoProfile.h"

#include "FaifoTokens.h"

namespace faifo {
namespace {

Profile& storage() {
    static Profile profile = Profile::ketPlus();
    return profile;
}

} // namespace

QString Profile::monoFamily() const { return Tokens::installedFamily(monoFamilies); }

const Profile& Profile::current() { return storage(); }

void Profile::setCurrent(const Profile& profile) { storage() = profile; }

} // namespace faifo
