import { useAppTheme } from '@/contexts/theme-context';
import { formatDateForDisplay, formatTimeForDisplay } from '@/utils/untis-helpers';
import React from 'react';
import { ActivityIndicator, Modal, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import DateTimePickerModal from 'react-native-modal-datetime-picker';

// Known buildings at OTH Regensburg
export const BUILDINGS = [
    { code: '', label: 'Alle Gebäude', codes: [] },
    { code: 'ABC', label: 'Maschinenbau-Gebäude (A / B / C)', codes: ['A', 'B', 'C'] },
    { code: 'DE', label: 'Hörsalgebäude am Forum (D / E)', codes: ['D', 'E'] },
    { code: 'GHIJ', label: 'Haus der Technik (G / H / I / J)', codes: ['G', 'H', 'I', 'J'] },
    { code: 'K', label: 'Informatik / Mathematik (K)', codes: ['K'] },
    { code: 'L', label: 'Architektur (L)', codes: ['L'] },
    { code: 'P', label: 'Prüfeninger Straße (P)', codes: ['P'] },
    { code: 'STRQ', label: 'Seybothstraße (S / T / R / Q)', codes: ['S', 'T', 'R', 'Q'] },
    { code: 'U', label: 'Sammelgebäude (U)', codes: ['U'] },
    { code: 'W', label: 'Haus für Innovation und Transfer (W)', codes: ['W'] },
    { code: 'Y', label: 'Studierendenhaus (Y)', codes: ['Y'] },
    { code: 'BL', label: 'Building Lab (BL)', codes: ['BL'] },
    { code: 'TB', label: 'TechBase (TB)', codes: ['TB'] },
];

export interface RoomInfo {
    id: number;
    name: string;
    longName: string;
}

interface RoomSearchProps {
    date: Date;
    startTime: Date;
    endTime: Date;
    selectedBuilding: string;
    freeRooms: RoomInfo[];
    loading: boolean;
    searchPerformed: boolean;
    showDatePicker: boolean;
    showStartTimePicker: boolean;
    showEndTimePicker: boolean;
    onDateChange: (date: Date) => void;
    onStartTimeChange: (time: Date) => void;
    onEndTimeChange: (time: Date) => void;
    onBuildingChange: (building: string) => void;
    onSearch: () => void;
    onShowDatePicker: (show: boolean) => void;
    onShowStartTimePicker: (show: boolean) => void;
    onShowEndTimePicker: (show: boolean) => void;
}

export function RoomSearch({
    date,
    startTime,
    endTime,
    selectedBuilding,
    freeRooms,
    loading,
    searchPerformed,
    showDatePicker,
    showStartTimePicker,
    showEndTimePicker,
    onDateChange,
    onStartTimeChange,
    onEndTimeChange,
    onBuildingChange,
    onSearch,
    onShowDatePicker,
    onShowStartTimePicker,
    onShowEndTimePicker,
}: RoomSearchProps) {
    const { colors } = useAppTheme();
    const styles = createStyles(colors);
    const [showBuildingPicker, setShowBuildingPicker] = React.useState(false);

    const selectedBuildingLabel = BUILDINGS.find(b => b.code === selectedBuilding)?.label || 'Alle Gebäude';

    const handleDateConfirm = (selectedDate: Date) => {
        onShowDatePicker(false);
        onDateChange(selectedDate);
    };

    const handleStartTimeConfirm = (selectedTime: Date) => {
        onShowStartTimePicker(false);
        const minutes = Math.round(selectedTime.getMinutes() / 15) * 15;
        selectedTime.setMinutes(minutes);
        onStartTimeChange(selectedTime);
    };

    const handleEndTimeConfirm = (selectedTime: Date) => {
        onShowEndTimePicker(false);
        const minutes = Math.round(selectedTime.getMinutes() / 15) * 15;
        selectedTime.setMinutes(minutes);
        onEndTimeChange(selectedTime);
    };

    return (
        <ScrollView style={styles.container}>
            <Text style={styles.title}>Freie Räume suchen</Text>

            <View style={styles.form}>
                <Text style={styles.label}>Datum</Text>
                <Pressable style={styles.pickerButton} onPress={() => onShowDatePicker(true)}>
                    <Text style={styles.pickerButtonText}>{formatDateForDisplay(date)}</Text>
                </Pressable>
                <DateTimePickerModal
                    isVisible={showDatePicker}
                    mode="date"
                    date={date}
                    onConfirm={handleDateConfirm}
                    onCancel={() => onShowDatePicker(false)}
                />

                <Text style={styles.label}>Von (Uhrzeit)</Text>
                <Pressable style={styles.pickerButton} onPress={() => onShowStartTimePicker(true)}>
                    <Text style={styles.pickerButtonText}>
                        {formatTimeForDisplay(startTime.getHours(), startTime.getMinutes())}
                    </Text>
                </Pressable>
                <DateTimePickerModal
                    isVisible={showStartTimePicker}
                    mode="time"
                    date={startTime}
                    onConfirm={handleStartTimeConfirm}
                    onCancel={() => onShowStartTimePicker(false)}
                    minuteInterval={15}
                />

                <Text style={styles.label}>Bis (Uhrzeit)</Text>
                <Pressable style={styles.pickerButton} onPress={() => onShowEndTimePicker(true)}>
                    <Text style={styles.pickerButtonText}>
                        {formatTimeForDisplay(endTime.getHours(), endTime.getMinutes())}
                    </Text>
                </Pressable>
                <DateTimePickerModal
                    isVisible={showEndTimePicker}
                    mode="time"
                    date={endTime}
                    onConfirm={handleEndTimeConfirm}
                    onCancel={() => onShowEndTimePicker(false)}
                    minuteInterval={15}
                />

                <Text style={styles.label}>Gebäude</Text>
                <Pressable style={styles.pickerButton} onPress={() => setShowBuildingPicker(true)}>
                    <Text style={styles.pickerButtonText}>{selectedBuildingLabel}</Text>
                </Pressable>

                <Modal
                    visible={showBuildingPicker}
                    transparent
                    animationType="slide"
                    onRequestClose={() => setShowBuildingPicker(false)}
                >
                    <Pressable style={styles.modalOverlay} onPress={() => setShowBuildingPicker(false)}>
                        <View style={styles.modalContent}>
                            <Text style={styles.modalTitle}>Gebäude auswählen</Text>
                            <ScrollView style={styles.buildingList}>
                                {BUILDINGS.map((building) => (
                                    <Pressable
                                        key={building.code || 'all'}
                                        style={[
                                            styles.buildingItem,
                                            selectedBuilding === building.code && styles.buildingItemSelected,
                                        ]}
                                        onPress={() => {
                                            onBuildingChange(building.code);
                                            setShowBuildingPicker(false);
                                        }}
                                    >
                                        <Text
                                            style={[
                                                styles.buildingItemText,
                                                selectedBuilding === building.code && styles.buildingItemTextSelected,
                                            ]}
                                        >
                                            {building.label}
                                        </Text>
                                    </Pressable>
                                ))}
                            </ScrollView>
                            <Pressable style={styles.modalCloseButton} onPress={() => setShowBuildingPicker(false)}>
                                <Text style={styles.modalCloseButtonText}>Abbrechen</Text>
                            </Pressable>
                        </View>
                    </Pressable>
                </Modal>

                <Pressable
                    style={[styles.primaryButton, loading && styles.primaryButtonDisabled]}
                    onPress={onSearch}
                    disabled={loading}
                >
                    <Text style={styles.primaryButtonText}>
                        {loading ? 'Suche läuft...' : 'Freie Räume suchen'}
                    </Text>
                </Pressable>
            </View>

            {loading && <ActivityIndicator size="large" color={colors.primary} style={{ marginTop: 20 }} />}

            {searchPerformed && !loading && (
                <View style={styles.results}>
                    <Text style={styles.resultsTitle}>{freeRooms.length} freie Räume gefunden</Text>
                    <Text style={styles.resultsSubtitle}>
                        {formatDateForDisplay(date)},{' '}
                        {formatTimeForDisplay(startTime.getHours(), startTime.getMinutes())} -{' '}
                        {formatTimeForDisplay(endTime.getHours(), endTime.getMinutes())}
                    </Text>

                    {freeRooms.map((room) => (
                        <View key={room.id} style={styles.roomItem}>
                            <Text style={styles.roomName}>{room.name}</Text>
                            {room.longName !== room.name && (
                                <Text style={styles.roomLongName}>{room.longName}</Text>
                            )}
                        </View>
                    ))}

                    {freeRooms.length === 0 && (
                        <Text style={styles.noRoomsText}>
                            Keine freien Räume in diesem Zeitraum gefunden.
                        </Text>
                    )}
                </View>
            )}
        </ScrollView>
    );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>['colors']) =>
    StyleSheet.create({
        container: {
            flex: 1,
            padding: 16,
        },
        title: {
            fontSize: 20,
            fontWeight: '600',
            color: colors.text,
            marginBottom: 20,
            textAlign: 'center',
        },
        form: {
            marginBottom: 20,
        },
        label: {
            fontSize: 14,
            color: colors.textSecondary,
            marginBottom: 8,
            marginTop: 12,
        },
        pickerButton: {
            height: 48,
            borderColor: colors.border,
            borderWidth: 1,
            borderRadius: 8,
            backgroundColor: colors.surface,
            justifyContent: 'center',
            paddingHorizontal: 16,
        },
        pickerButtonText: {
            fontSize: 16,
            color: colors.text,
        },
        primaryButton: {
            backgroundColor: colors.primary,
            paddingVertical: 14,
            paddingHorizontal: 20,
            borderRadius: 8,
            alignItems: 'center',
            justifyContent: 'center',
            marginTop: 20,
        },
        primaryButtonDisabled: {
            opacity: 0.6,
        },
        primaryButtonText: {
            color: '#fff',
            fontSize: 16,
            fontWeight: '600',
        },
        results: {
            marginTop: 20,
        },
        resultsTitle: {
            fontSize: 16,
            fontWeight: '600',
            color: colors.text,
            marginBottom: 4,
        },
        resultsSubtitle: {
            fontSize: 14,
            color: colors.textSecondary,
            marginBottom: 16,
        },
        roomItem: {
            paddingVertical: 12,
            paddingHorizontal: 12,
            borderBottomWidth: 1,
            borderBottomColor: colors.border,
            backgroundColor: colors.cardBackground,
        },
        roomName: {
            fontSize: 16,
            fontWeight: '600',
            color: colors.text,
        },
        roomLongName: {
            fontSize: 13,
            color: colors.textSecondary,
            marginTop: 2,
        },
        noRoomsText: {
            textAlign: 'center',
            marginTop: 40,
            color: colors.textSecondary,
            fontSize: 14,
        },
        modalOverlay: {
            flex: 1,
            backgroundColor: 'rgba(0, 0, 0, 0.5)',
            justifyContent: 'flex-end',
        },
        modalContent: {
            backgroundColor: colors.surface,
            borderTopLeftRadius: 20,
            borderTopRightRadius: 20,
            paddingTop: 20,
            paddingBottom: 34,
            maxHeight: '70%',
        },
        modalTitle: {
            fontSize: 18,
            fontWeight: '600',
            color: colors.text,
            textAlign: 'center',
            marginBottom: 16,
        },
        buildingList: {
            maxHeight: 400,
        },
        buildingItem: {
            paddingVertical: 14,
            paddingHorizontal: 20,
            borderBottomWidth: 1,
            borderBottomColor: colors.border,
        },
        buildingItemSelected: {
            backgroundColor: colors.primary + '20',
        },
        buildingItemText: {
            fontSize: 16,
            color: colors.text,
        },
        buildingItemTextSelected: {
            color: colors.primary,
            fontWeight: '600',
        },
        modalCloseButton: {
            marginTop: 16,
            marginHorizontal: 20,
            paddingVertical: 14,
            borderRadius: 8,
            backgroundColor: colors.border,
            alignItems: 'center',
        },
        modalCloseButtonText: {
            fontSize: 16,
            color: colors.text,
            fontWeight: '500',
        },
    });
