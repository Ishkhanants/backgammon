# Flutter's Gradle plugin picks this file up for release builds.
#
# The ads SDK brings in old Room and WorkManager versions that create these classes
# by reflection. Their own rules keep the class but not its constructor, which R8 now
# removes, and the release build then crashes at start. Debug builds are not affected.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
