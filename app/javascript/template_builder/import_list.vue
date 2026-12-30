<template>
  <div class="vg-ui">
    <div v-if="selectedSheetIndex === null && spreadsheet">
      <form @submit.prevent="[selectedSheetIndex = $refs.selectWorksheet.value, buildDefaultMappings()]">
        <label class="vg-ui label">
          {{ t('select_worksheet') }}
        </label>
        <select
          ref="selectWorksheet"
          class="base-select"
        >
          <option
            v-for="(sheet, index) in spreadsheet"
            :key="index"
            :value="index"
          >
            {{ sheet[0] || index }}
          </option>
        </select>
        <button class="base-button mt-4 w-full">
          {{ t('open') }}
        </button>
      </form>
    </div>
    <div v-else-if="selectedSheetIndex !== null">
      <div
        v-for="submitter in submitters"
        :key="submitter.uuid"
        class="mb-4"
      >
        <div
          v-if="submitters.length > 1"
          class="px-3 border-y py-2 border-base-300 text-center w-full"
        >
          {{ submitter.name }}
        </div>
        <div class="flex">
          <div class="relative w-full py-2 px-2 text-sm">
            {{ t('recipient_field') }}
          </div>
          <div class="relative w-full py-2 pl-4 text-sm">
            {{ t('spreadsheet_column') }}
          </div>
        </div>
        <div
          v-for="mapping in mappings.filter((m) => m.submitter_uuid === submitter.uuid)"
          :key="mapping.uuid"
          class="mb-2"
        >
          <div class="flex">
            <select
              class="base-select !select-sm !h-10"
              :class="{ '!text-gray-300': !mapping.field_name }"
              required
              @change="selectMappingField(mapping, $event.target.selectedOptions[0])"
            >
              <option
                disabled
                value=""
                :selected="!mapping.field_name"
              >
                {{ t('select_field') }}
              </option>
              <option
                v-for="(field, index) in selectFieldsForSubmitter(submitter)"
                :key="index"
                :value="field.name"
                :selected="!mapping.is_variable && mapping.field_name === field.name"
                class="text-base-content"
              >
                {{ field.name }}
              </option>
              <template v-if="submitters.length === 1">
                <option
                  v-for="variablePath in variablePaths"
                  :key="variablePath"
                  :value="variablePath"
                  :selected="mapping.is_variable && mapping.field_name === variablePath"
                  data-variable="true"
                  class="text-base-content"
                >
                  {{ variablePath }}
                </option>
              </template>
            </select>
            <div class="flex items-center px-1">
              <IconArrowsHorizontal style="width: 19px; height: 19px" />
            </div>
            <div class="w-full relative">
              <select
                class="base-select !select-sm !h-10"
                :class="{ '!text-gray-300': !mapping.column_index && mapping.column_index != 0 }"
                required
                @change="mapping.column_index = parseInt($event.target.value)"
              >
                <option
                  disabled
                  value=""
                  :selected="mapping.column_index == null"
                >
                  {{ t('select_column') }}
                </option>
                <template
                  v-for="(column, index) in columns"
                  :key="index"
                >
                  <option
                    v-if="column"
                    :value="index"
                    :selected="index === mapping.column_index"
                    class="text-base-content"
                  >
                    {{ column }}
                  </option>
                </template>
              </select>
              <div
                v-if="mapping.column_index != null"
                class="absolute top-0 bottom-0 right-1 flex items-center"
              >
                <span
                  class="tooltip tooltip-bottom-end pr-1 tooltip-pre"
                  style="padding-top: 2px"
                  :data-tip="[0, 1, 2].map((i) => rows[i]?.[mapping.column_index] ?? '---').join('\n')"
                >
                  <button
                    class="btn btn-xs btn-circle bg-white border-0 border-gray-300"
                    @click.prevent
                  >
                    <IconInfoCircle class="h-4 w-4" />
                  </button>
                </span>
              </div>
            </div>
            <div class="flex items-center pl-1">
              <span
                class="tooltip tooltip-left"
                :data-tip="t('remove')"
              >
                <button
                  :disabled="mappings.filter((m) => m.submitter_uuid === submitter.uuid).length < 2"
                  class="btn btn-xs btn-circle"
                  @click.prevent="mappings.splice(mappings.indexOf(mapping), 1)"
                >
                  <IconX class="h-3.5 w-3.5" />
                </button>
              </span>
            </div>
          </div>
        </div>
        <div>
          <button
            class="btn btn-sm btn-primary w-full !normal-case font-medium"
            @click.prevent="addMapping(submitter)"
          >
            <IconPlus class="w-4 h-4" />
            {{ submitters.length === 1 && variablePaths.length ? t('add_mapping') : t('new_field_mapping') }}
          </button>
        </div>
      </div>
      <div
        v-if="submitters.length > 1 && mappings.some((m) => m.is_variable)"
        class="mb-4"
      >
        <div class="px-3 border-y py-2 border-base-300 text-center w-full">
          {{ t('variables') }}
        </div>
        <div class="mt-2">
          <div
            v-for="mapping in mappings.filter((m) => m.is_variable)"
            :key="mapping.uuid"
            class="mb-2"
          >
            <div class="flex">
              <input
                class="base-input !h-10 w-full text-sm"
                :value="mapping.field_name"
                readonly
              >
              <div class="flex items-center px-1">
                <IconArrowsHorizontal style="width: 19px; height: 19px" />
              </div>
              <div class="w-full relative">
                <select
                  class="base-select !select-sm !h-10"
                  :class="{ '!text-gray-300': !mapping.column_index && mapping.column_index != 0 }"
                  @change="mapping.column_index = parseInt($event.target.value)"
                >
                  <option
                    disabled
                    value=""
                    :selected="mapping.column_index == null"
                  >
                    {{ t('select_column') }}
                  </option>
                  <template
                    v-for="(column, index) in columns"
                    :key="index"
                  >
                    <option
                      v-if="column"
                      :value="index"
                      :selected="index === mapping.column_index"
                      class="text-base-content"
                    >
                      {{ column }}
                    </option>
                  </template>
                </select>
                <div
                  v-if="mapping.column_index != null"
                  class="absolute top-0 bottom-0 right-1 flex items-center"
                >
                  <span
                    class="tooltip tooltip-bottom-end pr-1 tooltip-pre"
                    style="padding-top: 2px"
                    :data-tip="[0, 1, 2].map((i) => rows[i]?.[mapping.column_index] ?? '---').join('\n')"
                  >
                    <button
                      class="btn btn-xs btn-circle bg-white border-0 border-gray-300"
                      @click.prevent
                    >
                      <IconInfoCircle class="h-4 w-4" />
                    </button>
                  </span>
                </div>
              </div>
              <div class="flex items-center pl-1">
                <span
                  class="tooltip tooltip-left"
                  :data-tip="t('remove')"
                >
                  <button
                    class="btn btn-xs btn-circle"
                    @click.prevent="mappings.splice(mappings.indexOf(mapping), 1)"
                  >
                    <IconX class="h-3.5 w-3.5" />
                  </button>
                </span>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div class="mt-5">
        <div class="flex items-center justify-between mb-2">
          <div class="font-semibold">
            {{ t('preview') }}
          </div>
          <div class="text-sm">
            {{ t('valid_entries') }}: {{ validEntriesCount }}
            <span
              v-if="invalidEntriesCount"
              class="text-error"
            >
              · {{ t('invalid_entries') }}: {{ invalidEntriesCount }}
            </span>
          </div>
        </div>
        <div
          v-if="previewColumns.length"
          class="overflow-x-auto border border-base-300 rounded-lg"
        >
          <table class="table table-sm w-full">
            <thead>
              <tr>
                <th class="w-12">
                  #
                </th>
                <th
                  v-for="column in previewColumns"
                  :key="column.uuid"
                >
                  {{ column.label }}
                </th>
                <th>
                  {{ t('status') }}
                </th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="previewRow in previewRows"
                :key="previewRow.number"
                :class="{
                  'bg-error/10': previewRow.validation.errors.length,
                  'bg-warning/10': !previewRow.validation.errors.length && previewRow.validation.duplicateOf !== null
                }"
              >
                <td>
                  {{ previewRow.number }}
                </td>
                <td
                  v-for="column in previewColumns"
                  :key="column.uuid"
                  class="max-w-[200px] truncate"
                  :title="previewRow.values[column.uuid]"
                >
                  {{ previewRow.values[column.uuid] || '—' }}
                </td>
                <td class="text-xs">
                  <span
                    v-if="previewRow.validation.errors.length"
                    class="text-error"
                  >
                    {{ previewRow.validation.errors.join(' ') }}
                  </span>
                  <span
                    v-else-if="previewRow.validation.duplicateOf !== null"
                    class="text-warning"
                  >
                    {{ t('duplicate_of_row', { row: previewRow.validation.duplicateOf + 2 }) }}
                  </span>
                  <span
                    v-else
                    class="text-success"
                  >
                    {{ t('valid') }}
                  </span>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        <div
          v-else
          class="text-sm text-gray-500"
        >
          {{ t('map_fields_to_preview') }}
        </div>
        <div
          v-if="rows.length > previewLimit"
          class="text-xs text-gray-500 mt-1"
        >
          {{ t('preview_limited', { count: previewLimit, total: rows.length }) }}
        </div>
        <div
          v-if="invalidRowSummaries.length"
          class="mt-2 text-xs text-error space-y-1 max-h-40 overflow-y-auto"
        >
          <div
            v-for="summary in invalidRowSummaries"
            :key="summary.number"
          >
            {{ t('row_error', { row: summary.number, errors: summary.errors.join(' ') }) }}
          </div>
        </div>
        <div
          v-if="duplicateEntriesCount"
          class="text-xs mt-2 text-warning"
        >
          {{ t('duplicates_will_be_skipped', { count: duplicateEntriesCount }) }}
        </div>
        <div class="text-xs text-gray-500 mt-2">
          {{ t('existing_submissions_will_be_skipped') }}
        </div>
        <div class="mt-3">
          <button
            type="button"
            class="btn btn-primary w-full !normal-case font-medium"
            :disabled="hasValidationErrors || !submissionsData.length"
            @click="confirmReview"
          >
            {{ t('review_import', { count: validEntriesCount }) }}
          </button>
          <div
            v-if="reviewConfirmed"
            class="text-success text-sm text-center mt-2"
          >
            {{ t('review_confirmed') }}
          </div>
        </div>
      </div>
      <div v-if="reviewConfirmed">
        <input
          name="submissions_json"
          hidden
          :value="JSON.stringify(submissionsData)"
        >
      </div>
      <div
        class="px-3 border-y py-2 border-base-300 text-center w-full text-sm font-semibold"
      >
        {{ t('total_entries') }}: {{ rows.length }}
        <template v-if="multitenant">
          / {{ maxRows }}
        </template>
      </div>
    </div>
    <div
      v-else
    >
      <div
        class="flex h-52 w-full"
        @dragover.prevent
        @drop.prevent="onDropFiles"
      >
        <label
          class="w-full relative bg-base-200/20  hover:bg-base-200/30 rounded-md border border-2 border-base-content/10 border-dashed"
          for="import_list_file"
          :class="{ 'opacity-50': isLoading }"
        >
          <div class="absolute top-0 right-0 left-0 bottom-0 flex items-center justify-center">
            <div class="flex flex-col items-center">
              <IconInnerShadowTop
                v-if="isLoading"
                class="animate-spin"
                :width="40"
                :height="40"
              />
              <IconCloudUpload
                v-else
                :width="40"
                :height="40"
              />
              <div
                class="font-medium text-lg mb-1"
              >
                {{ t('upload_csv_spreadsheet') }}
              </div>
              <div class="text-sm">
                <span class="font-medium">{{ t('click_to_upload') }}</span> {{ t('or_drag_and_drop_files') }}
              </div>
              <div class="text-xs text-gray-500 mt-1">
                {{ t('csv_file_requirements', { size: maxFileSize / 1024 / 1024, rows: maxRows }) }}
              </div>
            </div>
          </div>
          <form
            ref="form"
            class="hidden"
          >
            <input
              id="import_list_file"
              ref="input"
              type="file"
              name="file"
              accept=".csv"
              @change="onSelectFile"
            >
          </form>
        </label>
      </div>
      <div class="text-center mt-2">
        {{ t('or') }} <a
          :download="`${template.name}.csv`"
          :href="`data:text/csv;base64,${csvBase64}`"
          class="link font-medium"
        >{{ t('download') }}</a> {{ t('a_sample_spreadsheet_to_fill_and_import') }}
      </div>
    </div>
  </div>
</template>

<script>
import { IconCloudUpload, IconX, IconPlus, IconArrowsHorizontal, IconInfoCircle, IconInnerShadowTop } from '@tabler/icons-vue'
import { v4 } from 'uuid'

export default {
  name: 'FileDropzone',
  components: {
    IconCloudUpload,
    IconX,
    IconArrowsHorizontal,
    IconPlus,
    IconInfoCircle,
    IconInnerShadowTop
  },
  props: {
    template: {
      type: Object,
      required: true
    },
    multitenant: {
      type: Boolean,
      required: false,
      default: false
    },
    uploadUrl: {
      type: String,
      required: false,
      default: '/upload_spreadsheet'
    },
    maxRows: {
      type: Number,
      required: false,
      default: 1000
    },
    maxFileSize: {
      type: Number,
      required: false,
      default: 5242880
    },
    authenticityToken: {
      type: String,
      required: false,
      default: ''
    },
    i18n: {
      type: Object,
      required: false,
      default: () => ({})
    }
  },
  data () {
    return {
      isLoading: false,
      spreadsheet: null,
      selectedSheetIndex: null,
      mappings: [],
      previewLimit: 100,
      reviewConfirmed: false
    }
  },
  computed: {
    table () {
      return this.spreadsheet[this.selectedSheetIndex][1]
    },
    submissionsByRow () {
      return this.rows.map((row) => this.buildSubmission(row))
    },
    submissionsData () {
      return this.submissionsByRow.filter((submission, index) => {
        return submission && this.rowValidations[index].errors.length === 0
      })
    },
    duplicateRowIndexes () {
      const seen = new Map()
      const duplicates = {}

      this.submissionsByRow.forEach((submission, index) => {
        if (!submission) return

        const key = this.submissionDuplicateKey(submission)

        if (seen.has(key)) {
          duplicates[index] = seen.get(key)
        } else {
          seen.set(key, index)
        }
      })

      return duplicates
    },
    rowValidations () {
      const emailPattern = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/

      return this.rows.map((row, index) => {
        const errors = []

        this.submitters.forEach((submitter) => {
          const emailMapping = this.mappings.find((mapping) => {
            return mapping.submitter_uuid === submitter.uuid && mapping.field_name?.toLowerCase() === 'email'
          })

          const email = emailMapping?.column_index != null
            ? this.cellValue(row, emailMapping.column_index)
            : ''

          if (!email) {
            errors.push(this.t('email_required', { role: submitter.name }))
          } else if (!emailPattern.test(email)) {
            errors.push(this.t('invalid_email', { role: submitter.name }))
          }
        })

        this.mappings.forEach((mapping) => {
          if (mapping.is_variable || !mapping.field_name || mapping.column_index == null) return

          const field = this.template.fields.find((templateField) => {
            return templateField.submitter_uuid === mapping.submitter_uuid &&
              templateField.name === mapping.field_name
          })

          if (field?.required && !this.fieldValuePresent(field, row[mapping.column_index])) {
            errors.push(this.t('required_field', { field: mapping.field_name }))
          }
        })

        const duplicateOf = this.duplicateRowIndexes[index]

        return { errors, duplicateOf: duplicateOf === undefined ? null : duplicateOf }
      })
    },
    previewColumns () {
      return this.mappings
        .filter((mapping) => mapping.field_name && mapping.column_index != null)
        .map((mapping) => {
          const submitter = this.submitters.find((item) => item.uuid === mapping.submitter_uuid)
          const label = this.submitters.length > 1 && submitter
            ? `${submitter.name}: ${mapping.field_name}`
            : mapping.field_name

          return { uuid: mapping.uuid, label, columnIndex: mapping.column_index }
        })
    },
    previewRows () {
      return this.rows.slice(0, this.previewLimit).map((row, index) => {
        const values = {}

        this.previewColumns.forEach((column) => {
          values[column.uuid] = this.cellValue(row, column.columnIndex)
        })

        return { number: index + 2, values, validation: this.rowValidations[index] }
      })
    },
    validEntriesCount () {
      return this.rowValidations.filter((validation) => {
        return validation.errors.length === 0 && validation.duplicateOf === null
      }).length
    },
    invalidEntriesCount () {
      return this.rowValidations.filter((validation) => validation.errors.length > 0).length
    },
    invalidRowSummaries () {
      return this.rowValidations
        .map((validation, index) => ({ number: index + 2, errors: validation.errors }))
        .filter((summary) => summary.errors.length > 0)
    },
    duplicateEntriesCount () {
      return this.rowValidations.filter((validation) => validation.duplicateOf !== null).length
    },
    hasValidationErrors () {
      return this.rowValidations.some((validation) => validation.errors.length > 0)
    },
    csvBase64 () {
      const rows = []

      this.submitters.forEach((submitter) => {
        this.selectFieldsForSubmitter(submitter).forEach((field) => {
          rows.push(this.submitters.length > 1 ? `${submitter.name} - ${field.name}` : field.name)
        })
      })

      rows.push(...this.variablePaths)

      const csv = rows.map(item => {
        if (/[",\n]/.test(item)) {
          return `"${item.replace(/"/g, '""')}"`
        } else {
          return item
        }
      }).join(',')

      return window.btoa(window.unescape(window.encodeURIComponent(csv + '\n' + rows.map(() => '').join(',') + '\n')))
    },
    submitters () {
      return this.template.submitters.filter((submitter) => {
        return !submitter.invite_by_uuid && !submitter.optional_invite_by_uuid && !submitter.invite_via_field_uuid
      })
    },
    fieldTypesIndex () {
      return this.template.fields.reduce((acc, field) => {
        acc[field.submitter_uuid] ||= {}

        if (field.name) {
          acc[field.submitter_uuid][field.name] = field.type
        }

        return acc
      }, {})
    },
    variablePaths () {
      return this.buildVariablePaths(this.template.variables_schema || {}, []).map((path) => path.join('.'))
    },
    columns () {
      return this.table[0]
    },
    form () {
      return this.$el.closest('form')
    },
    fieldTypes () {
      return ['text', 'cells', 'date', 'number', 'radio', 'select', 'checkbox', 'image']
    },
    defaultFields () {
      return [
        { name: 'Name' },
        { name: 'Email' },
        { name: 'Phone' }
      ]
    },
    rows () {
      return this.table.slice(1)
    }
  },
  watch: {
    selectedSheetIndex () {
      this.reviewConfirmed = false
      document.getElementById('list_form_buttons')?.classList?.add('hidden')
    },
    mappings: {
      handler () {
        this.reviewConfirmed = false
        document.getElementById('list_form_buttons')?.classList?.add('hidden')
      },
      deep: true
    }
  },
  beforeUnmount () {
    document.getElementById('list_form_buttons')?.classList?.add('hidden')
  },
  methods: {
    t (key, params = {}) {
      let value = this.i18n[key] || key

      Object.entries(params).forEach(([param, replacement]) => {
        value = value.replace(`%{${param}}`, () => replacement)
      })

      return value
    },
    onDropFiles (e) {
      this.uploadFile(e.dataTransfer.files[0])
    },
    onSelectFile (e) {
      this.uploadFile(e.target.files[0])
    },
    cellValue (row, columnIndex) {
      return (row[columnIndex] ?? '').toString().trim()
    },
    fieldValuePresent (field, value) {
      if (field.type === 'checkbox') {
        return [true, '1', 'true', 'TRUE', 'True', 'yes', 'YES', 'Yes'].includes(value)
      }

      return (value ?? '').toString().trim() !== ''
    },
    buildSubmission (row) {
      const submittersIndex = {}
      const variables = {}

      this.mappings.forEach((mapping) => {
        if (mapping.is_variable) {
          if (mapping.column_index != null) {
            this.assignVariable(variables, mapping.field_name.split('.'), row[mapping.column_index])
          }
        } else if (mapping.field_name && mapping.column_index != null) {
          submittersIndex[mapping.submitter_uuid] ||= {
            uuid: mapping.submitter_uuid,
            role: this.submitters.find((s) => s.uuid === mapping.submitter_uuid).name,
            fields: []
          }

          if (['name', 'email', 'phone', 'external_id'].includes(mapping.field_name.toLowerCase())) {
            submittersIndex[mapping.submitter_uuid][mapping.field_name.toLowerCase()] = row[mapping.column_index]
          }

          const fieldType = this.fieldTypesIndex[mapping.submitter_uuid]?.[mapping.field_name]

          if (fieldType && fieldType !== 'phone') {
            submittersIndex[mapping.submitter_uuid].fields.push({
              name: mapping.field_name, default_value: row[mapping.column_index], readonly: true
            })
          }
        }
      })

      if (Object.keys(submittersIndex).length === 0) return null

      const submission = { submitters: this.submitters.map((s) => submittersIndex[s.uuid]).filter(Boolean) }

      if (Object.keys(variables).length !== 0) {
        submission.variables = variables
      }

      return submission
    },
    submissionDuplicateKey (submission) {
      const recipients = submission.submitters.map((submitter) => {
        return [submitter.uuid, (submitter.email || '').toString().trim().toLowerCase()]
      })

      return JSON.stringify(recipients.sort())
    },
    confirmReview () {
      if (this.hasValidationErrors || !this.submissionsData.length) return

      this.reviewConfirmed = true
      document.getElementById('list_form_buttons')?.classList?.remove('hidden')
    },
    addMapping (submitter) {
      this.mappings.push({ uuid: v4(), field_name: '', column_index: null, submitter_uuid: submitter.uuid })
    },
    selectFieldsForSubmitter (submitter) {
      const templateFields = this.template.fields.filter((field) => {
        return field.submitter_uuid === submitter.uuid &&
          field.name &&
          this.fieldTypes.includes(field.type) &&
          this.defaultFields.every((f) => field.name?.toLowerCase() !== f.name?.toLowerCase())
      })

      const fields = [...this.defaultFields, ...templateFields]

      if (this.spreadsheet && this.columns.includes('external_id')) {
        fields.push({ name: 'external_id' })
      }

      return fields
    },
    buildVariablePaths (schema, prefix) {
      return Object.entries(schema).flatMap(([key, node]) => {
        if (node.disabled || node.type === 'array') {
          return []
        } else if (node.type === 'object' && node.properties) {
          return this.buildVariablePaths(node.properties, [...prefix, key])
        } else {
          return [[...prefix, key]]
        }
      })
    },
    assignVariable (variables, path, value) {
      const parent = path.slice(0, -1).reduce((acc, key) => {
        acc[key] ||= {}

        return acc[key]
      }, variables)

      parent[path[path.length - 1]] = value
    },
    selectMappingField (mapping, option) {
      mapping.field_name = option.value
      mapping.is_variable = option.dataset.variable === 'true'
    },
    buildDefaultMappings () {
      this.submitters.forEach((submitter) => {
        const fields = this.selectFieldsForSubmitter(submitter)

        fields.forEach((field) => {
          const columnIndex = this.columns.findIndex((column, index) => {
            return column &&
              column.toString().toLowerCase().includes(field.name?.toLowerCase()) &&
              this.mappings.every((m) => m.column_index !== index)
          })

          if (columnIndex !== -1 && this.rows.some((row) => row[columnIndex])) {
            this.mappings.push({ uuid: v4(), field_name: field.name, column_index: columnIndex, submitter_uuid: submitter.uuid })
          }
        })

        if (!this.mappings.some((m) => m.field_name.toLowerCase() === 'name' && m.submitter_uuid === submitter.uuid)) {
          this.mappings.unshift({ uuid: v4(), field_name: 'Name', submitter_uuid: submitter.uuid })
        }

        if (!this.mappings.some((m) => m.field_name.toLowerCase() === 'email' && m.submitter_uuid === submitter.uuid)) {
          this.mappings.unshift({ uuid: v4(), field_name: 'Email', submitter_uuid: submitter.uuid })
        }
      })

      this.variablePaths.forEach((variablePath) => {
        const columnIndex = this.columns.findIndex((column, index) => {
          return column &&
            column.toString().toLowerCase() === variablePath.toLowerCase() &&
            this.mappings.every((m) => m.column_index !== index)
        })

        const isMatched = columnIndex !== -1 && this.rows.some((row) => row[columnIndex])

        if (this.submitters.length > 1) {
          this.mappings.push({ uuid: v4(), field_name: variablePath, is_variable: true, column_index: isMatched ? columnIndex : null, submitter_uuid: null })
        } else if (isMatched) {
          this.mappings.push({ uuid: v4(), field_name: variablePath, is_variable: true, column_index: columnIndex, submitter_uuid: this.submitters[0].uuid })
        }
      })
    },
    uploadFile (file) {
      if (!file || this.isLoading) return

      if (!file.name || !file.name.toLowerCase().endsWith('.csv')) {
        return alert(this.t('csv_file_only'))
      }

      if (file.size > this.maxFileSize) {
        return alert(this.t('csv_file_too_large', { size: Math.round(this.maxFileSize / 1024 / 1024) }))
      }

      this.isLoading = true
      this.reviewConfirmed = false
      this.spreadsheet = null
      this.selectedSheetIndex = null
      this.mappings = []

      document.getElementById('list_form_buttons')?.classList?.add('hidden')

      const formData = new FormData()

      formData.append('file', file)

      return fetch(this.uploadUrl, {
        method: 'POST',
        body: formData,
        headers: {
          'X-CSRF-Token': this.authenticityToken
        }
      }).then(async (resp) => {
        const data = await resp.json().catch(() => ({}))

        if (!resp.ok || data.error) {
          throw new Error(data.error || this.t('upload_failed'))
        }

        if (!Array.isArray(data) || data.length === 0) {
          throw new Error(this.t('upload_failed'))
        }

        return data
      }).then((data) => {
        this.spreadsheet = data

        if (data.length === 1) {
          this.selectedSheetIndex = 0

          this.buildDefaultMappings()
        }
      }).catch((error) => {
        alert(error.message)
      }).finally(() => {
        this.isLoading = false
        if (this.$refs.input) this.$refs.input.value = ''
      })
    }
  }
}
</script>
