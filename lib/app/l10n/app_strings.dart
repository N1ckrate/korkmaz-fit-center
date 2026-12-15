/// Complete Turkish (default) & English localization helper for Korkmaz Fit Center.
class AppStrings {
  const AppStrings(this.isTr);

  final bool isTr;

  // Brand & Navigation
  String get appName => 'Korkmaz Fit Center';
  String get appTagline => isTr ? 'ÇEVRİMDIŞI ATLETİK PERFORMANS' : 'OFFLINE ATHLETIC PERFORMANCE';
  String get navHome => isTr ? 'Ana Sayfa' : 'Home';
  String get navExplorer => isTr ? 'Hareketler' : 'Explorer';
  String get navPrograms => isTr ? 'Programlar' : 'Programs';
  String get navAnalytics => isTr ? 'Gelişim' : 'Analytics';
  String get navProfile => isTr ? 'Profil' : 'Profile';

  // Common actions
  String get start => isTr ? 'Başlat' : 'Start';
  String get save => isTr ? 'Kaydet' : 'Save';
  String get cancel => isTr ? 'İptal' : 'Cancel';
  String get delete => isTr ? 'Sil' : 'Delete';
  String get edit => isTr ? 'Düzenle' : 'Edit';
  String get add => isTr ? 'Ekle' : 'Add';
  String get close => isTr ? 'Kapat' : 'Close';
  String get clear => isTr ? 'Temizle' : 'Clear';
  String get active => isTr ? 'Aktif' : 'Active';
  String get all => isTr ? 'Tümü' : 'All';
  String get sets => isTr ? 'Set' : 'Sets';
  String get reps => isTr ? 'Tekrar' : 'Reps';
  String get rest => isTr ? 'Dinlenme' : 'Rest';
  String get kg => 'kg';
  String get cm => 'cm';
  String get min => isTr ? 'dk' : 'min';
  String get sec => isTr ? 'sn' : 'sec';
  String get hoursAgo => isTr ? 'saat önce' : 'h ago';

  // Home Dashboard
  String get welcomeBack => isTr ? 'Hoş geldin' : 'Welcome back';
  String get offlineReady => isTr ? '%100 Çevrimdışı Hazır' : '100% Offline Ready';
  String get todayWorkout => isTr ? 'Bugünkü Antrenman' : "Today's Workout";
  String get restDayTitle => isTr ? 'Bugün Dinlenme Günü' : 'Scheduled Rest Day';
  String get restDaySubtitle => isTr
      ? 'Toparlanma kas gelişiminin yarısıdır. İstersen serbest antrenman başlatabilirsin.'
      : 'Recovery drives growth. You can still start a freestyle or any program day.';
  String get startWorkout => isTr ? 'Antrenmana Başla' : 'Start Workout';
  String get resumeWorkout => isTr ? 'Aktif Antrenmana Dön' : 'Resume Active Workout';
  String get activeWorkoutBanner => isTr ? 'AKTİF ANTRENMAN DEVAM EDİYOR' : 'ACTIVE WORKOUT IN PROGRESS';
  String get startQuickWorkout => isTr ? 'Serbest Antrenman' : 'Quick Freestyle';
  String get streak => isTr ? 'Seri' : 'Streak';
  String get totalWorkouts => isTr ? 'Antrenman' : 'Workouts';
  String get thisWeek => isTr ? 'Bu Hafta' : 'This Week';
  String get recoveryHeatmap => isTr ? 'Kas Toparlanma Haritası (24–72s)' : 'Muscle Recovery Heatmap (24–72h)';
  String get recoveryHint => isTr
      ? 'Son 72 saatteki antrenmanlarına göre otomatik güncellenir.'
      : 'Auto-computed from your logged workouts over the last 72h.';
  String get fatigued => isTr ? 'Yorgun' : 'Fatigued';
  String get recovering => isTr ? 'Toparlanıyor' : 'Recovering';
  String get readyToTrain => isTr ? 'Hazır' : 'Ready';
  String get dailyWaterAndSupps => isTr ? 'Günlük Su & Takviye Takibi' : 'Daily Water & Supplements';
  String get waterIntake => isTr ? 'Su Tüketimi' : 'Water Intake';
  String get supplements => isTr ? 'Günlük Takviyeler' : 'Daily Supplements';
  String get plateCalculator => isTr ? 'Plaka Hesaplayıcı' : 'Plate Calculator';
  String get oneRmShort => isTr ? '1RM & Gelişim' : '1RM & Progress';

  // Anatomy Map
  String get frontView => isTr ? 'Ön Görünüm' : 'Front View';
  String get backView => isTr ? 'Arka Görünüm' : 'Back View';
  String get primaryMuscles => isTr ? 'Birincil Kaslar' : 'Primary Muscles';
  String get secondaryMuscles => isTr ? 'İkincil / Stabilizatör' : 'Secondary / Stabilizers';
  String get tapMuscleToFilter => isTr
      ? 'Filtrelemek için kas grubuna dokun'
      : 'Tap any muscle group to filter exercises';

  // Explorer & Exercise Detail
  String get exerciseEncyclopedia => isTr ? 'Hareket & Ekipman Ansiklopedisi' : 'Exercise & Equipment Encyclopedia';
  String get searchExercises => isTr ? 'Hareket, makine veya kas ara...' : 'Search exercise, machine, or muscle...';
  String get exercisesFound => isTr ? 'hareket listeleniyor' : 'exercises shown';
  String get compound => isTr ? 'Bileşik (Compound)' : 'Compound';
  String get isolation => isTr ? 'İzolasyon' : 'Isolation';
  String get formCues => isTr ? 'Doğru Form İpuçları' : 'Form Cues & Technique';
  String get breathingTip => isTr ? 'Nefes Tekniği' : 'Breathing Technique';
  String get commonMistakes => isTr ? 'Sık Yapılan Hatalar' : 'Common Mistakes';
  String get alternativeExercises => isTr ? 'Benzer / Alternatif Hareketler' : 'Alternative Exercises';
  String get alternativeSubtitle => isTr
      ? 'Makine doluysa veya değişiklik istiyorsan tek dokunuşla değiştir'
      : 'Machine occupied? Swap one of these substitutes right into your workout';
  String get swapIntoWorkout => isTr ? 'Antrenmana Değiştir' : 'Swap into Workout';
  String get addToActiveWorkout => isTr ? 'Aktif Antrenmana Ekle' : 'Add to Active Workout';
  String get swappedSuccess => isTr ? 'Hareket aktif antrenmanda değiştirildi!' : 'Swapped into your active workout!';
  String get addedToWorkout => isTr ? 'Aktif antrenmana eklendi!' : 'Added to active workout!';
  String get noActiveWorkoutForSwap => isTr
      ? 'Önce bir antrenman başlatın; ardından alternatif hareketi tek tıkla değiştirebilirsiniz.'
      : 'Start a workout first to swap this alternative directly into your session.';

  // Programs & Calendar
  String get programsAndCalendar => isTr ? 'Programlar & Takvim' : 'Programs & Calendar';
  String get workoutCalendar => isTr ? 'Antrenman Takvimi' : 'Workout Calendar';
  String get scheduledDay => isTr ? 'Planlı Gün' : 'Scheduled';
  String get completedDay => isTr ? 'Tamamlandı' : 'Completed';
  String get myPrograms => isTr ? 'Programlarım & Şablonlar' : 'My Programs & Templates';
  String get createCustomProgram => isTr ? 'Yeni Özel Program' : 'New Custom Program';
  String get setActive => isTr ? 'Aktif Yap' : 'Set Active';
  String get starterTemplate => isTr ? 'Hazır Şablon' : 'Starter Template';
  String get customSplit => isTr ? 'Özel Program' : 'Custom Split';
  String get programEditor => isTr ? 'Program Oluşturucu' : 'Program Builder';
  String get programName => isTr ? 'Program Adı' : 'Program Name';
  String get programDescription => isTr ? 'Kısa Açıklama' : 'Short Description';
  String get addWorkoutDay => isTr ? 'Antrenman Günü Ekle' : 'Add Workout Day';
  String get addExercise => isTr ? 'Hareket Ekle' : 'Add Exercise';
  String get dayName => isTr ? 'Gün Adı (Örn: Göğüs & Sırt)' : 'Day Name (e.g., Push Day)';

  // Live Active Workout
  String get liveWorkout => isTr ? 'Canlı Antrenman' : 'Live Workout';
  String get finishWorkout => isTr ? 'Bitir & Kaydet' : 'Finish & Save';
  String get discardWorkout => isTr ? 'İptal Et' : 'Discard';
  String get previousSession => isTr ? 'Önceki' : 'Prev';
  String get weight => isTr ? 'Ağırlık' : 'Weight';
  String get addSet => isTr ? '+ Set Ekle' : '+ Add Set';
  String get swapAlternative => isTr ? 'Alternatif Değiştir' : 'Swap Alternative';
  String get restTimer => isTr ? 'Dinlenme Sayacı' : 'Rest Timer';
  String get restFinished => isTr ? 'Dinlenme bitti! Yeni sete hazır.' : 'Rest complete! Ready for next set.';
  String get skipRest => isTr ? 'Atla' : 'Skip';
  String get newPrBadge => isTr ? 'YENİ REKOR (PR)!' : 'NEW PR!';
  String get workoutSaved => isTr ? 'Antrenman kaydedildi! Harika iş!' : 'Workout saved! Great session!';
  String get volume => isTr ? 'Hacim' : 'Volume';
  String get duration => isTr ? 'Süre' : 'Duration';
  String get completedSets => isTr ? 'Tamamlanan Set' : 'Completed Sets';

  // Plate Calculator
  String get plateCalcTitle => isTr ? 'Olimpik Bar Plaka Hesaplayıcı' : 'Olympic Barbell Plate Calculator';
  String get targetWeight => isTr ? 'Hedef Toplam Ağırlık (kg)' : 'Target Total Weight (kg)';
  String get barWeight => isTr ? 'Bar Ağırlığı' : 'Bar Weight';
  String get perSide => isTr ? 'Her Bir Tarafa Takılacak' : 'Load On Each Side';
  String get emptyBarOnly => isTr ? 'Sadece boş bar (ek plaka gerekmez)' : 'Empty bar only (no plates needed)';

  // Analytics & Body Measurements
  String get analyticsTitle => isTr ? 'Gelişim, 1RM & Vücut Ölçüleri' : 'Progress, 1RM & Measurements';
  String get overloadTab => isTr ? '1RM & Ağırlık' : '1RM & Overload';
  String get measurementsTab => isTr ? 'Vücut Ölçüleri' : 'Measurements';
  String get estimated1Rm => isTr ? 'Tahmini 1RM (Epley)' : 'Estimated 1RM (Epley)';
  String get personalRecords => isTr ? 'Kişisel Rekorlar (PR)' : 'Personal Records (PRs)';
  String get selectExercise => isTr ? 'Hareket Seçin' : 'Select Exercise';
  String get noWorkoutDataYet => isTr
      ? 'Henüz antrenman kaydı yok. İlk antrenmanını tamamladığında 1RM ve hacim grafikleri burada canlanacak!'
      : 'No workouts logged yet. Complete your first session to unlock 1RM & volume charts!';
  String get addMeasurement => isTr ? 'Ölçüm Ekle' : 'Add Measurement';
  String get bodyWeight => isTr ? 'Kilo (kg)' : 'Weight (kg)';
  String get chest => isTr ? 'Göğüs' : 'Chest';
  String get waist => isTr ? 'Bel' : 'Waist';
  String get arms => isTr ? 'Kol' : 'Arms';
  String get thighs => isTr ? 'Bacak' : 'Thighs';
  String get bodyFat => isTr ? 'Yağ Oranı (%)' : 'Body Fat (%)';
  String get noMeasurementsYet => isTr
      ? 'İlk kilo ve vücut ölçünü ekleyerek değişim grafiğini başlat.'
      : 'Log your first weight and body measurements to track your trend.';

  // Profile & Smart Recommendations & Settings
  String get profileTitle => isTr ? 'Kişisel Profil & Makrolar' : 'Personal Profile & Macros';
  String get athleteMetrics => isTr ? 'Kişisel Bilgiler & Hedef' : 'Body Metrics & Goal';
  String get nameLabel => isTr ? 'Ad / Takma Ad' : 'Name';
  String get heightLabel => isTr ? 'Boy (cm)' : 'Height (cm)';
  String get weightLabel => isTr ? 'Kilo (kg)' : 'Weight (kg)';
  String get ageLabel => isTr ? 'Yaş' : 'Age';
  String get sexLabel => isTr ? 'Biyolojik Cinsiyet' : 'Biological Sex';
  String get bodyFatOptional => isTr ? 'Yağ Oranı % (İsteğe Bağlı)' : 'Body Fat % (Optional)';
  String get experienceLabel => isTr ? 'Antrenman Deneyimi' : 'Training Experience';
  String get frequencyLabel => isTr ? 'Haftalık Antrenman Günü' : 'Training Days / Week';
  String get goalLabel => isTr ? 'Ana Hedef' : 'Primary Goal';
  String get dailyTargets => isTr ? 'Günlük Kalori & Makro Hedefleri' : 'Daily Calorie & Macro Targets';
  String get protein => isTr ? 'Protein' : 'Protein';
  String get carbs => isTr ? 'Karbonhidrat' : 'Carbs';
  String get fats => isTr ? 'Yağ' : 'Fats';
  String get smartRecommendations => isTr ? 'Akıllı Antrenman & Beslenme Önerileri' : 'Smart Training & Nutrition Coach';
  String get trainingPlanTips => isTr ? 'Antrenman Stratejisi' : 'Training Strategy';
  String get nutritionTips => isTr ? 'Beslenme Stratejisi' : 'Nutrition Strategy';
  String get settingsAndBackup => isTr ? 'Ayarlar & Çevrimdışı Yedekleme' : 'Settings & Offline Backup';
  String get language => isTr ? 'Uygulama Dili' : 'App Language';
  String get defaultRestTime => isTr ? 'Varsayılan Dinlenme Süresi' : 'Default Rest Timer';
  String get hapticFeedback => isTr ? 'Titreşim & Sesli Uyarı' : 'Haptic & Audio Alerts';
  String get exportJsonBackup => isTr ? 'JSON Yedek Dışa Aktar' : 'Export JSON Backup';
  String get importJsonBackup => isTr ? 'JSON Yedek İçe Aktar' : 'Import JSON Backup';
  String get backupCopied => isTr ? 'JSON yedeği panoya kopyalandı!' : 'JSON backup copied to clipboard!';
  String get backupImported => isTr ? 'Yedek başarıyla geri yüklendi!' : 'Backup restored successfully!';
  String get invalidBackup => isTr ? 'Geçersiz yedek JSON formatı.' : 'Invalid backup JSON format.';
  String get loadDemoData => isTr ? 'Örnek Veri Yükle (Demo)' : 'Load Sample Demo Data';
  String get demoLoaded => isTr
      ? 'Örnek antrenmanlar ve vücut ölçüleri eklendi!'
      : 'Sample workouts & body measurements loaded!';

  List<String> get weekdayShorts => isTr
      ? const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  List<String> get monthNames => isTr
      ? const [
          'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
          'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
        ]
      : const [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December',
        ];
}
